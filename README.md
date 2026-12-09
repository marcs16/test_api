# Test API

A small Ruby on Rails API focused on backend engineering practices: versioned endpoints, transactional writes, pagination, serialization, background jobs, external API integration, automated tests, and OpenAPI documentation.

## Stack

- Ruby 3.1.7
- Rails 6.1
- SQLite
- RSpec
- FactoryBot
- Shoulda Matchers
- ActiveModelSerializers
- Kaminari
- ActiveJob
- Sidekiq
- Rswag / OpenAPI

## What this project demonstrates

- Versioned REST endpoints under `/api/v1`
- Pagination with a maximum page size
- Transactional creation of related records
- Service objects for application logic
- Background-job orchestration
- External HTTP integration through a dedicated client
- Serializer-based JSON responses
- Consistent API error responses
- OpenAPI/Swagger documentation
- Automated model, request, service, and job specs
- GitHub Actions CI

## API endpoints

### List books

```http
GET /api/v1/books
```

Optional pagination:

```text
/api/v1/books?page[number]=1&page[size]=20
```

Page size is capped at 100.

### Create a book and author

```http
POST /api/v1/books
Content-Type: application/json
```

Example payload:

```json
{
  "book": {
    "title": "Domain-Driven Rails",
    "published_at": 2024
  },
  "author": {
    "first_name": "Jane",
    "last_name": "Doe",
    "age": 34
  }
}
```

The operation runs inside a database transaction. After the book is created, a background job is enqueued for the external integration.

### Delete a book

```http
DELETE /api/v1/books/:id
```

### Authentication demo

```http
POST /api/v1/authenticate
```

This endpoint is intentionally lightweight and returns a demo token when email and password are provided. It is included to demonstrate request validation and API error responses, not production authentication.

## OpenAPI documentation

Start the application and open:

```text
http://localhost:3000/api-docs
```

The OpenAPI document is generated from request specs with Rswag.

Generate it manually with:

```bash
bundle exec rake rswag:specs:swaggerize
```

## Setup

Clone the repository:

```bash
git clone https://github.com/marcs16/test_api.git
cd test_api
```

Install dependencies:

```bash
bundle install
```

Prepare the database and load demo data:

```bash
bundle exec rails db:prepare
bundle exec rails db:seed
```

Or use:

```bash
bundle exec rails db:setup
```

## Demo data

The seed is idempotent and creates:

- 2 authors
- 3 books

You can safely run it multiple times:

```bash
bundle exec rails db:seed
```

Verify the seeded records:

```bash
bundle exec rails runner 'puts "Authors: #{Author.count}, Books: #{Book.count}"'
```

## Run the API

```bash
bundle exec rails server
```

Then query:

```bash
curl http://localhost:3000/api/v1/books
```

## Background jobs

Creating a book enqueues `CreatePostApiJob`.

The job loads the book and calls the JSONPlaceholder integration through `JsonPlaceholder::PostClient`. Integration failures are retried and missing records are discarded.

For local experimentation with Sidekiq, run Redis and then:

```bash
bundle exec sidekiq
```

The application code uses ActiveJob, so job execution behavior depends on the configured queue adapter for the environment.

## Tests

Run the full suite:

```bash
bundle exec rspec
```

Generate OpenAPI documentation and run tests:

```bash
bundle exec rake rswag:specs:swaggerize
bundle exec rspec
```

## CI

GitHub Actions runs on pushes and pull requests. The workflow:

- installs Ruby dependencies
- prepares the test database
- generates the OpenAPI document
- runs the RSpec suite

## Project structure

Key backend components:

```text
app/controllers/api/v1/
app/jobs/
app/services/books/
app/services/json_placeholder/
app/serializers/
spec/requests/api/v1/
spec/jobs/
spec/models/
swagger/v1/
```

## Notes

This repository started as a small Rails API exercise and was later hardened to better demonstrate production-oriented backend practices: smaller controllers, transactional service objects, pagination, background processing, external integrations, structured errors, automated tests, and API documentation.
