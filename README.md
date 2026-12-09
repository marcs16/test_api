# Test API

A Ruby on Rails API focused on production-oriented backend practices: versioned REST endpoints, transactional writes, pagination, serialization, background jobs, external API integration, automated tests, and OpenAPI documentation.

## Tech stack

- Ruby 3.1.7
- Rails 6.1.5
- SQLite
- RSpec
- FactoryBot
- Shoulda Matchers
- ActiveModelSerializers
- Kaminari
- ActiveJob
- Sidekiq
- Rswag / OpenAPI
- GitHub Actions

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
- CI on pushes and pull requests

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

This endpoint is intentionally lightweight and returns a demo token when email and password are provided. It demonstrates request validation and structured API errors; it is not intended as production authentication.

## OpenAPI documentation

Start the application and open:

```text
http://localhost:3000/api-docs
```

The OpenAPI document is generated from request specs with Rswag.

Generate it manually:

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

Or:

```bash
bundle exec rails db:setup
```

## Demo data

The seed is idempotent and creates:

- 2 authors
- 3 books

It can safely be run more than once:

```bash
bundle exec rails db:seed
```

Verify the records:

```bash
bundle exec rails runner 'puts "Authors: #{Author.count}, Books: #{Book.count}"'
```

## Running the API

```bash
bundle exec rails server
```

Example request:

```bash
curl http://localhost:3000/api/v1/books
```

## Background jobs

Creating a book enqueues `CreatePostApiJob`.

The job loads the book and delegates the external request to `JsonPlaceholder::PostClient`. Integration failures are retried and missing records are discarded.

For local experimentation with Sidekiq, start Redis and run:

```bash
bundle exec sidekiq
```

The application uses ActiveJob, so execution behavior depends on the queue adapter configured for the environment.

## Testing

Run the full suite:

```bash
bundle exec rspec
```

Generate the OpenAPI document and run tests:

```bash
bundle exec rake rswag:specs:swaggerize
bundle exec rspec
```

## Continuous integration

GitHub Actions runs on pushes and pull requests. The workflow:

- installs Ruby dependencies
- prepares the test database
- generates the OpenAPI document
- runs the RSpec suite

## Backend structure

```text
app/controllers/api/v1/
app/jobs/
app/models/
app/services/books/
app/services/json_placeholder/
app/serializers/
spec/requests/api/v1/
spec/jobs/
spec/models/
swagger/v1/
```

## Design notes

The API keeps controllers focused on HTTP concerns while service objects handle application logic. Related writes are wrapped in transactions, responses are serialized consistently, external HTTP communication is isolated behind a client, and asynchronous work is delegated through ActiveJob.

## Project evolution

This repository began as a small Rails API exercise and was later hardened to better demonstrate backend engineering practices: smaller controllers, transactional service objects, pagination, background processing, external integrations, structured errors, automated tests, CI, and API documentation.
