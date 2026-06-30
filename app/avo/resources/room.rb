class Avo::Resources::Room < Avo::BaseResource
  self.includes = [:creator]

  def fields
    field :id, as: :id
    field :name, as: :text, link_to_record: true
    field :type, as: :text
    field :creator, as: :belongs_to
    field :messages_count, as: :number, hide_on: :forms do
      record.messages.count
    end
    field :members_count, as: :number, hide_on: :forms do
      record.memberships.count
    end
  end
end
