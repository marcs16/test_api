require "net/http"

module JsonPlaceholder
  class PostClient
    class Error < StandardError; end

    BASE_URL = "https://jsonplaceholder.typicode.com".freeze

    def create_for(book)
      uri = URI("#{BASE_URL}/posts")
      request = Net::HTTP::Post.new(
        uri,
        "Content-Type" => "application/json",
        "Accept" => "application/json"
      )
      request.body = payload(book).to_json

      response = Net::HTTP.start(
        uri.hostname,
        uri.port,
        use_ssl: uri.scheme == "https",
        open_timeout: 3,
        read_timeout: 5
      ) { |http| http.request(request) }

      return JSON.parse(response.body) if response.is_a?(Net::HTTPSuccess)

      raise Error, "JsonPlaceholder returned HTTP #{response.code}"
    rescue Timeout::Error, SocketError, Errno::ECONNREFUSED => e
      raise Error, e.message
    end

    private

    def payload(book)
      {
        title: book.title,
        body: "Book published in #{book.published_at}",
        userId: book.author_id
      }
    end
  end
end
