# == Schema Information
#
# Table name: boosts
#
#  id         :integer          not null, primary key
#  message_id :integer          not null
#  booster_id :integer          not null
#  content    :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_boosts_on_booster_id  (booster_id)
#  index_boosts_on_message_id  (message_id)
#

class Boost < ApplicationRecord
  belongs_to :message, touch: true
  belongs_to :booster, class_name: "User", default: -> { Current.user }

  scope :ordered, -> { order(:created_at) }
end
