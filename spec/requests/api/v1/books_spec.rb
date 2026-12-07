require "swagger_helper"

RSpec.describe "Books API", type: :request, openapi_spec: "v1/swagger.yaml" do
  let(:author) { create(:author) }

  path "/api/v1/books" do
    get "Lists books" do
      tags "Books"
      produces "application/json"

      parameter name: :"page[number]",
                in: :query,
                required: false,
                schema: { type: :integer, minimum: 1 },
                description: "Page number"

      parameter name: :"page[size]",
                in: :query,
                required: false,
                schema: { type: :integer, minimum: 1, maximum: 100 },
                description: "Number of records per page. Values above 100 are capped at 100."

      response "200", "books listed" do
        schema "$ref" => "#/components/schemas/books_collection_response"

        let(:"page[number]") { 1 }
        let(:"page[size]") { 2 }

        before do
          create_list(:book, 3, author: author)
        end

        run_test! do |response|
          body = JSON.parse(response.body)

          expect(body["data"].length).to eq(2)
          expect(body.dig("meta", "message")).to eq("Books list")
          expect(body.dig("meta", "pagination")).to include(
            "current_page" => 1,
            "per_page" => 2,
            "total_count" => 3,
            "total_pages" => 2
          )
        end
      end
    end

    post "Creates a book and author" do
      tags "Books"
      consumes "application/json"
      produces "application/json"

      parameter name: :payload,
                in: :body,
                schema: { "$ref" => "#/components/schemas/create_book_request" }

      response "201", "book created" do
        schema "$ref" => "#/components/schemas/book_response"

        let(:payload) do
          {
            book: {
              title: "Domain-Driven Rails",
              published_at: 2024
            },
            author: {
              first_name: "Jane",
              last_name: "Doe",
              age: 34
            }
          }
        end

        before do
          @book_count = Book.count
          @author_count = Author.count
        end

        run_test! do |response|
          book = Book.order(:id).last
          body = JSON.parse(response.body)

          expect(Book.count).to eq(@book_count + 1)
          expect(Author.count).to eq(@author_count + 1)
          expect(body.dig("meta", "message")).to eq("Book successfully created")
          expect(body.dig("data", "id").to_i).to eq(book.id)
          expect(CreatePostApiJob).to have_been_enqueued.with(book.id)
        end
      end

      response "422", "validation failed" do
        schema "$ref" => "#/components/schemas/error_response"

        let(:payload) do
          {
            book: {
              title: "Domain-Driven Rails",
              published_at: nil
            },
            author: {
              first_name: "Jane",
              last_name: "Doe",
              age: 34
            }
          }
        end

        before do
          @book_count = Book.count
          @author_count = Author.count
        end

        run_test! do |response|
          body = JSON.parse(response.body)

          expect(Book.count).to eq(@book_count)
          expect(Author.count).to eq(@author_count)
          expect(body.dig("error", "code")).to eq("record_invalid")
          expect(body.dig("error", "details")).to have_key("published_at")
        end
      end
    end
  end

  path "/api/v1/books/{id}" do
    delete "Deletes a book" do
      tags "Books"
      produces "application/json"

      parameter name: :id,
                in: :path,
                required: true,
                schema: { type: :integer }

      response "204", "book deleted" do
        let(:book) { create(:book, author: author) }
        let(:id) { book.id }

        before do
          book
          @book_count = Book.count
        end

        run_test! do
          expect(Book.count).to eq(@book_count - 1)
        end
      end

      response "404", "book not found" do
        schema "$ref" => "#/components/schemas/error_response"

        let(:id) { 0 }

        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body.dig("error", "code")).to eq("record_not_found")
        end
      end
    end
  end
end
