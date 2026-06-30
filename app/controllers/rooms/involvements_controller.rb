class Rooms::InvolvementsController < ApplicationController
  include RoomScoped

  def show
    @involvement = @membership.involvement
  end

  def update
    @membership.update!(involvement: params[:involvement])
    broadcast_visibility_changes
    redirect_to room_involvement_url(@room)
  end

  private

  def broadcast_visibility_changes
    if @room.direct?
      # No sidebar changes for direct rooms
    elsif @membership.involved_in_invisible?
      broadcast_remove_to @membership.user, :rooms, target: [@room, :list]
    elsif @membership.involvement_previously_was.inquiry.invisible?
      broadcast_prepend_to @membership.user, :rooms, target: :shared_rooms,
        partial: "rooms/sidebars/shared", locals: {room: @room}
    end
  end
end
