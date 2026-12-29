import { Controller } from "@hotwired/stimulus"
import { showDialog } from "dialog"

// Uploads the file as soon as the visitor picks it. The upload uses
// XMLHttpRequest because fetch cannot report upload progress.
export default class extends Controller {
  static targets = [ "input", "status", "name", "percent", "progress", "amount" ]
  static values = { maxSize: Number, tooBigMessage: String }

  submit() {
    const file = this.inputTarget.files[0]
    if (!file) return

    if (file.size > this.maxSizeValue) {
      this.#refuse("That file is too big", this.tooBigMessageValue)
      return
    }

    const request = new XMLHttpRequest()
    request.open("POST", this.element.action)
    request.setRequestHeader("Accept", "text/html")
    request.upload.addEventListener("progress", (event) => this.#showProgress(event.loaded, event.total))
    request.addEventListener("loadend", () => this.#finish(request))

    this.nameTarget.textContent = file.name
    this.#showProgress(0, file.size)
    this.statusTarget.hidden = false
    request.send(new FormData(this.element))
  }

  #showProgress(loaded, total) {
    this.progressTarget.max = total
    this.progressTarget.value = loaded
    this.percentTarget.textContent = `${total > 0 ? Math.floor(loaded / total * 100) : 0}%`
    this.amountTarget.textContent = `${humanSize(loaded)} of ${humanSize(total)}`
  }

  #finish(request) {
    this.statusTarget.hidden = true

    if (request.status >= 200 && request.status < 300) {
      this.inputTarget.value = ""
      Turbo.visit(window.location.href, { action: "replace" })
    } else {
      this.#refuse("Upload failed", refusalReason(request) ?? "Check your connection and try again.")
    }
  }

  #refuse(title, message) {
    this.inputTarget.value = ""
    showDialog({ title, message })
  }
}

// The server renders the page again with the reason when it refuses a file.
function refusalReason(request) {
  const page = new DOMParser().parseFromString(request.responseText, "text/html")
  return page.querySelector("[data-upload-error]")?.textContent
}

function humanSize(bytes) {
  const megabyte = 1024 * 1024
  return bytes < megabyte ? `${Math.ceil(bytes / 1024)} KB` : `${(bytes / megabyte).toFixed(1)} MB`
}
