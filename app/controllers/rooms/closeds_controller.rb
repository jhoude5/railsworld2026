class Rooms::ClosedsController < RoomsController
  before_action :set_room, only: %i[show edit update]
  before_action :ensure_admin, only: %i[update destroy]

  DEFAULT_ROOM_NAME = "New room"

  def show
    redirect_to room_url(@room)
  end

  def new
    @room = Rooms::Closed.new(name: DEFAULT_ROOM_NAME)
    @users = User.all.order(:email)
  end

  def create
    room = Rooms::Closed.create_for(room_params, users: grantees)
    broadcast_create_room(room)
    redirect_to room_url(room)
  end

  def edit
    selected_user_ids = @room.users.pluck(:id)
    @selected_users, @unselected_users = User.all.order(:email).partition { |u| selected_user_ids.include?(u.id) }
  end

  def update
    @room.update!(room_params)
    @room.memberships.revise(granted: grantees, revoked: revokees)
    broadcast_update_room
    redirect_to room_url(@room)
  end

  private

  def grantees
    User.where(id: grantee_ids)
  end

  def revokees
    @room.users.where.not(id: grantee_ids)
  end

  def grantee_ids
    params.fetch(:user_ids, [])
  end

  def broadcast_create_room(room)
    html = render_to_string(partial: "rooms/sidebars/shared", locals: {room: room})
    room.users.each { |user| broadcast_prepend_to user, :rooms, target: :shared_rooms, html: html }
  end

  def broadcast_update_room
    html = render_to_string(partial: "rooms/sidebars/shared", locals: {room: @room})
    @room.users.each { |user| broadcast_replace_to user, :rooms, target: [@room, :list], html: html }
  end
end
