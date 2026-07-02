# == Schema Information
#
# Table name: rooms
#
#  id         :integer          not null, primary key
#  type       :string           not null
#  name       :string
#  creator_id :integer          not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_rooms_on_creator_id  (creator_id)
#

class Rooms::Direct < Room
  class << self
    def find_or_create_for(users)
      find_for(users) || create_for({}, users: users)
    end

    private

    def find_for(users)
      all.joins(:users).detect do |room|
        Set.new(room.user_ids) == Set.new(users.pluck(:id))
      end
    end
  end

  def default_involvement
    "everything"
  end
end
