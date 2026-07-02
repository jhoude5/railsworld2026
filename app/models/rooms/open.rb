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

class Rooms::Open < Room
  after_save_commit :grant_access_to_all_users

  private

  def grant_access_to_all_users
    memberships.grant_to(User.active) if type_previously_changed?(to: "Rooms::Open")
  end
end
