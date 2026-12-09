authors = [
  {
    first_name: 'Jane',
    last_name: 'Doe',
    age: 34
  },
  {
    first_name: 'Martin',
    last_name: 'Fowler',
    age: 62
  }
].map do |attributes|
  author = Author.find_or_initialize_by(
    first_name: attributes[:first_name],
    last_name: attributes[:last_name]
  )

  author.age = attributes[:age]
  author.save!
  author
end

books = [
  {
    title: 'Domain-Driven Rails',
    published_at: 2024,
    author: authors[0]
  },
  {
    title: 'Practical API Design',
    published_at: 2023,
    author: authors[0]
  },
  {
    title: 'Refactoring Patterns',
    published_at: 2019,
    author: authors[1]
  }
]

books.each do |attributes|
  book = Book.find_or_initialize_by(
    title: attributes[:title],
    author: attributes[:author]
  )

  book.published_at = attributes[:published_at]
  book.save!
end
