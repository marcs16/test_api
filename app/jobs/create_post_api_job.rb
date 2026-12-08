class CreatePostApiJob < ApplicationJob
  queue_as :default

  retry_on JsonPlaceholder::PostClient::Error, wait: 5.seconds, attempts: 3
  discard_on ActiveRecord::RecordNotFound

  def perform(book_id)
    book = Book.find(book_id)
    JsonPlaceholder::PostClient.new.create_for(book)
  end
end
