class Rooms::DirectsController < RoomsController
  before_action :set_room, only: %i[edit destroy]

  def new
    @room = Rooms::Direct.new
    @users = User.where.not(id: current_user.id).order(:email)
  end

  def create
    room = Rooms::Direct.find_or_create_for(selected_users)
    broadcast_create_room(room)
    redirect_to room_url(room)
  end

  private

  def selected_users
    User.where(id: selected_user_ids + [current_user.id])
  end

  def selected_user_ids
    params.fetch(:user_ids, [])
  end

  def broadcast_create_room(room)
    room.memberships.each do |membership|
      membership.broadcast_prepend_to membership.user, :rooms, target: :direct_rooms,
        partial: "rooms/sidebars/direct", locals: {room: room}
    end
  end
end
