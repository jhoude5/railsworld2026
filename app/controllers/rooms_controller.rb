class RoomsController < ApplicationController
  before_action :set_room, only: %i[show destroy]
  before_action :ensure_admin, only: %i[destroy]

  def index
    redirect_to room_url(current_user.chat_rooms.last || root_url)
  end

  def show
    @messages = find_messages
  end

  def destroy
    @room.destroy
    broadcast_remove_room
    redirect_to root_url
  end

  private

  def set_room
    if room = current_user.chat_rooms.find_by(id: params[:room_id] || params[:id])
      @room = room
    else
      redirect_to root_url, alert: "Room not found or inaccessible"
    end
  end

  def ensure_admin
    head :forbidden unless current_user.admin?
  end

  def find_messages
    messages = @room.messages.with_creator.with_attachment_details.with_boosts

    if show_first = messages.find_by(id: params[:message_id])
      messages.page_around(show_first)
    else
      messages.last_page
    end
  end

  def room_params
    params.require(:room).permit(:name)
  end

  def broadcast_remove_room
    broadcast_remove_to :rooms, target: [@room, :list]
  end
end
