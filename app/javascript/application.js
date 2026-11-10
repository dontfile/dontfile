// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import { Turbo } from "@hotwired/turbo-rails"
import "controllers"
import { showDialog } from "dialog"

Turbo.config.forms.confirm = (title, form) => showDialog({
  title,
  message: form.dataset.turboConfirmMessage,
  confirmLabel: form.dataset.turboConfirmButton,
  cancellable: true
})
