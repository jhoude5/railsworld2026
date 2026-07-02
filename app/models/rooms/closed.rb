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

class Rooms::Closed < Room
end
