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
