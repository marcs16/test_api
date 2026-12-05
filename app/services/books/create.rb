module Books
  class Create
    def initialize(book_params:, author_params:)
      @book_params = book_params
      @author_params = author_params
    end

    def call
      ActiveRecord::Base.transaction do
        author = Author.create!(@author_params)
        book = Book.create!(@book_params.merge(author: author))

        CreatePostApiJob.perform_later(book.id)

        book
      end
    end
  end
end
