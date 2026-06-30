class MessagesController < ApplicationController
  include ActiveStorage::SetCurrent, RoomScoped

  before_action :set_message, only: %i[show edit update destroy]
  before_action :ensure_message_owner, only: %i[edit update destroy]

  layout false, only: :index

  def index
    @messages = find_paged_messages

    if @messages.any?
      fresh_when @messages
    else
      head :no_content
    end
  end

  def create
    @message = @room.messages.create_with_attachment!(message_params)
    @message.broadcast_create
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def show
  end

  def edit
  end

  def update
    @message.update!(message_params)
    @message.broadcast_replace_to @room, :messages,
      target: [@message, :presentation],
      partial: "messages/presentation",
      attributes: {maintain_scroll: true}
    redirect_to room_message_url(@room, @message)
  end

  def destroy
    @message.destroy
    @message.broadcast_remove
  end

  private

  def set_message
    @message = @room.messages.find(params[:id])
  end

  def ensure_message_owner
    head :forbidden unless current_user.admin? || @message.creator == current_user
  end

  def find_paged_messages
    messages = @room.messages.with_creator

    if params[:before].present?
      messages.page_before(@room.messages.find(params[:before]))
    elsif params[:after].present?
      messages.page_after(@room.messages.find(params[:after]))
    else
      messages.last_page
    end
  end

  def message_params
    params.require(:message).permit(:body, :attachment, :client_message_id)
  end
end
