class Messages::BoostsController < ApplicationController
  before_action :set_message

  def create
    @boost = @message.boosts.create!(boost_params)
    broadcast_create
    redirect_to room_url(@message.room)
  end

  def destroy
    @boost = current_user.boosts.find(params[:id])
    @boost.destroy!
    broadcast_remove
  end

  private

  def set_message
    @message = current_user.chat_rooms.flat_map(&:messages).find { |m| m.id == params[:message_id].to_i }
    head :not_found unless @message
  end

  def boost_params
    params.require(:boost).permit(:content)
  end

  def broadcast_create
    @boost.broadcast_append_to @boost.message.room, :messages,
      target: "boosts_message_#{@boost.message.client_message_id}",
      partial: "messages/boosts/boost",
      attributes: {maintain_scroll: true}
  end

  def broadcast_remove
    @boost.broadcast_remove_to @boost.message.room, :messages
  end
end
