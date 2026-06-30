class Avo::Resources::Message < Avo::BaseResource
  self.includes = [:room, :creator]

  def fields
    field :id, as: :id
    field :room, as: :belongs_to
    field :creator, as: :belongs_to
    field :created_at, as: :date_time, sortable: true
  end
end
