// Shows the dialog in layouts/_dialog.html.erb in place of the browser's
// confirm() and alert().
export function showDialog({ title, message = "", confirmLabel = "OK", cancellable = false }) {
  const dialog = document.getElementById("dialog")
  const confirmButton = dialog.querySelector("[value=confirm]")
  const cancelButton = dialog.querySelector("[value=cancel]")

  dialog.querySelector("#dialog-title").textContent = title
  dialog.querySelector("#dialog-message").textContent = message
  confirmButton.textContent = confirmLabel
  confirmButton.classList.toggle("button--danger", cancellable)
  confirmButton.classList.toggle("button--primary", !cancellable)
  cancelButton.hidden = !cancellable

  dialog.returnValue = ""
  dialog.showModal()
  ;(cancellable ? cancelButton : confirmButton).focus()

  return new Promise((resolve) => {
    dialog.addEventListener("close", () => resolve(dialog.returnValue === "confirm"), { once: true })
  })
}
