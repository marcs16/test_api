require "rails_helper"

RSpec.describe "Books API", type: :request do
  let(:author) { create(:author) }

  describe "GET /api/v1/books" do
    it "returns books with pagination metadata" do
      create_list(:book, 3, author: author)

      get "/api/v1/books", params: { page: { number: 1, size: 2 } }

      body = JSON.parse(response.body)

      expect(response).to have_http_status(:ok)
      expect(body["data"].length).to eq(2)
      expect(body.dig("meta", "message")).to eq("Books list")
      expect(body.dig("meta", "pagination")).to include(
        "current_page" => 1,
        "per_page" => 2,
        "total_count" => 3,
        "total_pages" => 2
      )
    end

    it "caps page size to protect the endpoint" do
      create_list(:book, 2, author: author)

      get "/api/v1/books", params: { page: { number: 1, size: 500 } }

      expect(JSON.parse(response.body).dig("meta", "pagination", "per_page")).to eq(100)
    end
  end

  describe "POST /api/v1/books" do
    let(:payload) do
      {
        book: { title: "Domain-Driven Rails", published_at: 2024 },
        author: { first_name: "Jane", last_name: "Doe", age: 34 }
      }
    end

    it "creates the author and book atomically and enqueues the integration job" do
      expect do
        post "/api/v1/books", params: payload, as: :json
      end.to change(Book, :count).by(1)
        .and change(Author, :count).by(1)

      book = Book.order(:id).last
      body = JSON.parse(response.body)

      expect(response).to have_http_status(:created)
      expect(body.dig("meta", "message")).to eq("Book successfully created")
      expect(body.dig("data", "id").to_i).to eq(book.id)
      expect(CreatePostApiJob).to have_been_enqueued.with(book.id)
    end

    it "rolls back the author when the book is invalid" do
      invalid_payload = payload.deep_merge(book: { published_at: nil })

      expect do
        post "/api/v1/books", params: invalid_payload, as: :json
      end.to change(Book, :count).by(0)
        .and change(Author, :count).by(0)

      body = JSON.parse(response.body)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(body.dig("error", "code")).to eq("record_invalid")
      expect(body.dig("error", "details")).to have_key("published_at")
    end
  end

  describe "DELETE /api/v1/books/:id" do
    it "deletes a book" do
      book = create(:book, author: author)

      expect do
        delete "/api/v1/books/#{book.id}"
      end.to change(Book, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end

    it "returns a structured not-found error" do
      delete "/api/v1/books/0"

      body = JSON.parse(response.body)

      expect(response).to have_http_status(:not_found)
      expect(body.dig("error", "code")).to eq("record_not_found")
    end
  end
end
