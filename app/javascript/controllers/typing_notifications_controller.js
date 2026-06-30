import { Controller } from "@hotwired/stimulus"
import { cable } from "@hotwired/turbo-rails"

export default class extends Controller {
  static targets = ["author", "indicator"]
  static classes = ["active"]

  #channel
  #typingTimeout

  async connect() {
    const roomId = document.querySelector("meta[name='current-room-id']")?.content
    if (!roomId) return

    this.#channel = await cable.subscribeTo(
      { channel: "TypingNotificationsChannel", room_id: roomId },
      { received: this.#received.bind(this) }
    )
  }

  disconnect() {
    this.#channel?.unsubscribe()
    clearTimeout(this.#typingTimeout)
  }

  start() {
    this.#channel?.perform("start", {})
    clearTimeout(this.#typingTimeout)
    this.#typingTimeout = setTimeout(() => this.stop(), 3000)
  }

  stop() {
    this.#channel?.perform("stop", {})
    clearTimeout(this.#typingTimeout)
  }

  #received({ action, user }) {
    if (action === "start") {
      if (this.hasAuthorTarget) this.authorTarget.textContent = user.name
      if (this.hasIndicatorTarget) {
        this.indicatorTarget.classList.remove("opacity-0")
        this.indicatorTarget.classList.add("opacity-100")
      }
    } else {
      if (this.hasAuthorTarget) this.authorTarget.textContent = ""
      if (this.hasIndicatorTarget) {
        this.indicatorTarget.classList.add("opacity-0")
        this.indicatorTarget.classList.remove("opacity-100")
      }
    }
  }
}
