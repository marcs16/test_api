class Api::V1::BooksController < ApplicationController
  MAX_PAGE_SIZE = 100

  def index
    books = Book
      .includes(:author)
      .page(params.dig(:page, :number))
      .per(page_size)

    render json: books,
       meta: pagination_meta(books),
       status: :ok
  end

  def create
    book = Books::Create.new(
      book_params: book_params.to_h,
      author_params: author_params.to_h
    ).call

    render json: book, meta: { message: "Book successfully created" }, status: :created
  end

  def destroy
    Book.find(params[:id]).destroy!
    head :no_content
  end

  private

  def book_params
    params.require(:book).permit(:title, :published_at)
  end

  def author_params
    params.require(:author).permit(:first_name, :last_name, :age)
  end

  def pagination_meta(books)
    {
      message: "Books list",
      pagination: {
        current_page: books.current_page,
        total_pages: books.total_pages,
        per_page: books.limit_value,
        total_count: books.total_count
      }
    }
  end

  def page_size
    requested_size = params.dig(:page, :size).to_i
    return Book.default_per_page unless requested_size.positive?

    [requested_size, MAX_PAGE_SIZE].min
  end
end
