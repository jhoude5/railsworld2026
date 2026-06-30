class Rooms::OpensController < RoomsController
  before_action :set_room, only: %i[show edit update]
  before_action :ensure_admin, only: %i[update destroy]

  DEFAULT_ROOM_NAME = "New room"

  def show
    redirect_to room_url(@room)
  end

  def new
    @room = Rooms::Open.new(name: DEFAULT_ROOM_NAME)
    @users = User.all.order(:email)
  end

  def create
    room = Rooms::Open.create_for(room_params, users: current_user)
    broadcast_create_room(room)
    redirect_to room_url(room)
  end

  def edit
    @users = User.all.order(:email)
  end

  def update
    @room.update!(room_params)
    broadcast_update_room
    redirect_to room_url(@room)
  end

  private

  def broadcast_create_room(room)
    broadcast_prepend_to :rooms, target: :shared_rooms,
      partial: "rooms/sidebars/shared", locals: {room: room}
  end

  def broadcast_update_room
    broadcast_replace_to :rooms, target: [@room, :list],
      partial: "rooms/sidebars/shared", locals: {room: @room}
  end
end
