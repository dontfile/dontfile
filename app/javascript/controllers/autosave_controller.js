import { Controller } from "@hotwired/stimulus"

// Until a save succeeds, page refreshes from other visitors do not
// overwrite the text.
export default class extends Controller {
  static targets = [ "form", "text", "label", "retry" ]
  static values = { delay: { type: Number, default: 800 } }

  disconnect() {
    clearTimeout(this.timeout)
  }

  queue() {
    this.unsaved = true
    this.pending = true
    this.#showStatus("saving", "Saving…")
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.#save(), this.delayValue)
  }

  saved(event) {
    // Turbo leaves `success` out when a newer save cancels this one.
    if (event.detail.success === undefined) return

    this.saving = false
    if (this.pending) return

    if (event.detail.success) {
      this.unsaved = false
      this.#showStatus("saved", "Saved")
    } else {
      this.#showStatus("error", "Couldn’t save")
    }
  }

  retry() {
    this.#showStatus("saving", "Saving…")
    this.#save()
  }

  preserveTyping(event) {
    if (event.target === this.textTarget && this.unsaved) {
      event.preventDefault()
    }
  }

  #save() {
    this.pending = false
    this.saving = true
    this.formTarget.requestSubmit()
  }

  #showStatus(state, label) {
    this.labelTarget.dataset.state = state
    this.labelTarget.textContent = label
    this.retryTarget.hidden = state !== "error"
  }
}
