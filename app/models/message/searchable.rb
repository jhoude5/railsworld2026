module Message::Searchable
  extend ActiveSupport::Concern

  included do
    scope :search, ->(query) {
      joins("join message_search_index idx on messages.id = idx.rowid")
        .where("idx.body match ?", query)
        .ordered
    }
  end
end
