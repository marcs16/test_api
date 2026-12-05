class BookSerializer < ActiveModel::Serializer
  attributes :id, :title, :published_at, :author

  def author
    {
      id: object.author.id,
      name: [object.author.first_name, object.author.last_name].join(" "),
      age: object.author.age
    }
  end
end
