# Test API

Ruby on Rails API for managing books and authors.

The API includes versioned endpoints, pagination, background processing, JSON serialization, an external HTTP integration, automated tests, and OpenAPI documentation.


## Try the API

After [setup](#setup), load the [demo data](#demo-data), start Rails and visit **http://localhost:3000/api-docs** for interactive Swagger documentation.

Alternatively, list the seeded books:

```bash
curl 'http://localhost:3000/api/v1/books'
```

The seeded collection includes **Domain-Driven Rails**, **Practical API Design**, and **Refactoring Patterns**. The endpoint supports pagination; see [List books](#list-books).

### Design decision

Book and author creation are wrapped in a transaction so both records succeed or fail together. An Active Job is then enqueued for the external JSONPlaceholder integration; running that workflow locally requires Redis and Sidekiq. The authentication endpoint returns a static demonstration token and is not production authentication.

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
- Redis
- Rswag / OpenAPI
- GitHub Actions

## Requirements

- Ruby 3.1.7
- SQLite
- Redis

## API endpoints

All application endpoints are under:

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

The page size is capped at 100 records.

## Create a book and author

```http
POST /api/v1/books
Content-Type: application/json
```

Example request:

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

Author and book creation run inside a database transaction.

After the records are created, `CreatePostApiJob` is enqueued.

## Delete a book

```http
DELETE /api/v1/books/:id
```

## Authentication endpoint

```http
POST /api/v1/authenticate
```

When email and password are provided, the endpoint returns a static token:

```json
{
  "token": "123"
}
```

This endpoint does not implement production authentication.

## Background jobs

The application uses Sidekiq as the ActiveJob queue adapter.

Start Redis before running jobs.

Default Redis URL:

```text
redis://localhost:6379/0
```

You can override it with:

```env
REDIS_URL=redis://localhost:6379/0
```

Start Sidekiq:

```bash
bundle exec sidekiq
```

Creating a book enqueues `CreatePostApiJob`, which calls the JSONPlaceholder integration.

The job retries `JsonPlaceholder::PostClient::Error` up to 3 times and discards the job if the book no longer exists.

## External integration

The external client is located at:

```text
app/services/json_placeholder/post_client.rb
```

It sends a POST request to:

```text
https://jsonplaceholder.typicode.com/posts
```

## Serialization

Book responses are serialized with ActiveModelSerializers.

The serializer includes:

- id
- title
- published_at
- author information

## OpenAPI / Swagger

Interactive API documentation is available at:

```text
http://localhost:3000/api-docs
```

Generate the OpenAPI document with:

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

Or run both:

```bash
bundle exec rails db:setup
```

## Demo data

The seed creates:

- 2 authors
- 3 books

The seed can be run multiple times without duplicating those records.

## Run the API

Start Redis:

```bash
redis-server
```

Start Sidekiq:

```bash
bundle exec sidekiq
```

Start Rails:

```bash
bundle exec rails server
```

Example request:

```bash
curl http://localhost:3000/api/v1/books
```

## Tests

Run the full test suite:

```bash
bundle exec rspec
```

Generate the OpenAPI specification:

```bash
bundle exec rake rswag:specs:swaggerize
```

The test environment uses the ActiveJob test adapter, so Redis and Sidekiq are not required to run the RSpec suite.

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
