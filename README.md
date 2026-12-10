# Test API

A Ruby on Rails REST API built to demonstrate production-oriented backend engineering practices through a small books/authors domain.

The project focuses less on UI and more on API design, transactional application logic, pagination, background processing, external integrations, automated testing, and OpenAPI documentation.

## What this project demonstrates

- Versioned REST API design
- Service objects
- Database transactions
- Pagination and page-size limits
- JSON serialization
- Structured API errors
- Background jobs with ActiveJob
- Sidekiq integration
- External HTTP integrations
- Retry/discard behavior for asynchronous work
- RSpec request, model, service, and job specs
- OpenAPI documentation with Rswag
- GitHub Actions CI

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

## API design

All application endpoints are versioned under:

```text
/api/v1
```

Available routes:

```http
GET    /api/v1/books
POST   /api/v1/books
DELETE /api/v1/books/:id
POST   /api/v1/authenticate
```

## List books

```http
GET /api/v1/books
```

Pagination:

```text
/api/v1/books?page[number]=1&page[size]=20
```

The requested page size is capped at 100.

## Create a book and author

```http
POST /api/v1/books
Content-Type: application/json
```

Example:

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

Book and author creation is handled outside the controller and wrapped in a database transaction so related writes remain consistent.

After creation, background processing is enqueued for the external integration.

## Delete a book

```http
DELETE /api/v1/books/:id
```

## Authentication demo

```http
POST /api/v1/authenticate
```

This is intentionally a lightweight demonstration endpoint. It validates the request and returns a demo token when the required credentials are present.

It demonstrates API validation and structured error handling rather than production authentication.

## Architecture

Controllers remain focused on HTTP responsibilities while application logic is moved into dedicated components.

Key areas:

```text
app/controllers/api/v1/
app/models/
app/services/books/
app/services/json_placeholder/
app/jobs/
app/serializers/
```

### Transactional service

Book creation is delegated to:

```text
app/services/books/create.rb
```

The service coordinates related database changes inside a transaction rather than embedding the flow directly in the controller.

### External integration

External HTTP communication is isolated behind:

```text
app/services/json_placeholder/post_client.rb
```

This prevents provider-specific request logic from leaking into controllers or jobs.

### Background processing

Creating a book enqueues:

```text
CreatePostApiJob
```

The job:

- loads the related book
- delegates the HTTP call to the external client
- retries integration failures
- discards work when the underlying record no longer exists

This keeps external work outside the synchronous request path.

## Serialization

Book responses use **ActiveModelSerializers**, keeping response formatting separate from controller logic.

## OpenAPI / Swagger

Interactive API documentation:

```text
http://localhost:3000/api-docs
```

The OpenAPI document is generated from Rswag request specs.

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

Prepare the database:

```bash
bundle exec rails db:prepare
```

Load demo data:

```bash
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

Verify the result:

```bash
bundle exec rails runner 'puts "Authors: #{Author.count}, Books: #{Book.count}"'
```

## Run the API

```bash
bundle exec rails server
```

Example:

```bash
curl http://localhost:3000/api/v1/books
```

## Background jobs

The application uses ActiveJob and includes Sidekiq support.

For local Sidekiq execution, start Redis and run:

```bash
bundle exec sidekiq
```

Execution behavior depends on the queue adapter configured for the environment.

## Tests

Run the full suite:

```bash
bundle exec rspec
```

Generate the OpenAPI specification:

```bash
bundle exec rake rswag:specs:swaggerize
```

The test suite includes coverage for:

- models
- API requests
- service objects
- background jobs

## Continuous integration

GitHub Actions runs on pushes and pull requests.

The workflow:

- installs Ruby dependencies
- prepares the test database
- generates the OpenAPI specification
- runs the RSpec suite

## Project structure

```text
app/
  controllers/api/v1/
  jobs/
  models/
  serializers/
  services/
    books/
    json_placeholder/

spec/
  jobs/
  models/
  requests/api/v1/
  services/

swagger/
  v1/
```

## Project evolution

This repository began as a small Rails API exercise and was later expanded to demonstrate stronger backend engineering practices: smaller controllers, transactions, service objects, pagination, background work, external integrations, structured responses, automated testing, CI, and API documentation.
