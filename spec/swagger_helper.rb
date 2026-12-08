require "rails_helper"

RSpec.configure do |config|
  config.openapi_root = Rails.root.to_s + "/swagger"
  config.openapi_format = :yaml

  config.openapi_specs = {
    "v1/swagger.yaml" => {
      openapi: "3.0.1",
      info: {
        title: "Test API",
        version: "v1",
        description: "A small Rails API demonstrating versioned endpoints, pagination, transactional writes, background jobs, and external integrations."
      },
      servers: [
        {
          url: "http://localhost:3000",
          description: "Local development"
        }
      ],
      components: {
        schemas: {
          author: {
            type: :object,
            properties: {
              id: { type: :integer },
              name: { type: :string },
              age: { type: :integer }
            },
            required: %w[id name age]
          },
          book_attributes: {
            type: :object,
            properties: {
              title: { type: :string },
              published_at: { type: :integer },
              author: { "$ref" => "#/components/schemas/author" }
            },
            required: %w[title published_at author]
          },
          book_resource: {
            type: :object,
            properties: {
              id: { type: :string },
              type: { type: :string, example: "books" },
              attributes: { "$ref" => "#/components/schemas/book_attributes" }
            },
            required: %w[id type attributes]
          },
          pagination: {
            type: :object,
            properties: {
              current_page: { type: :integer },
              per_page: { type: :integer },
              total_pages: { type: :integer },
              total_count: { type: :integer }
            },
            required: %w[current_page per_page total_pages total_count]
          },
          books_collection_response: {
            type: :object,
            properties: {
              data: {
                type: :array,
                items: { "$ref" => "#/components/schemas/book_resource" }
              },
              meta: {
                type: :object,
                properties: {
                  message: { type: :string },
                  pagination: { "$ref" => "#/components/schemas/pagination" }
                },
                required: %w[message pagination]
              }
            },
            required: %w[data meta]
          },
          book_response: {
            type: :object,
            properties: {
              data: { "$ref" => "#/components/schemas/book_resource" },
              meta: {
                type: :object,
                properties: {
                  message: { type: :string }
                },
                required: %w[message]
              }
            },
            required: %w[data meta]
          },
          create_book_request: {
            type: :object,
            properties: {
              book: {
                type: :object,
                properties: {
                  title: { type: :string, example: "Domain-Driven Rails" },
                  published_at: { type: :integer, example: 2024 }
                },
                required: %w[title published_at]
              },
              author: {
                type: :object,
                properties: {
                  first_name: { type: :string, example: "Jane" },
                  last_name: { type: :string, example: "Doe" },
                  age: { type: :integer, example: 34 }
                },
                required: %w[first_name last_name age]
              }
            },
            required: %w[book author]
          },
          error_response: {
            type: :object,
            properties: {
              error: {
                type: :object,
                properties: {
                  code: { type: :string },
                  message: { type: :string, nullable: true },
                  details: {
                    type: :object,
                    nullable: true,
                    additionalProperties: {
                      type: :array,
                      items: { type: :string }
                    }
                  }
                },
                required: %w[code]
              }
            },
            required: %w[error]
          },
          authentication_request: {
            type: :object,
            properties: {
              user: {
                type: :object,
                properties: {
                  email: { type: :string, format: :email, example: "test@example.com" },
                  password: { type: :string, format: :password, example: "12345678" }
                },
                required: %w[email password]
              }
            },
            required: %w[user]
          },
          authentication_response: {
            type: :object,
            properties: {
              token: { type: :string, example: "123" }
            },
            required: %w[token]
          },
          authentication_error: {
            type: :object,
            properties: {
              errors: { type: :string }
            },
            required: %w[errors]
          }
        }
      }
    }
  }
end
