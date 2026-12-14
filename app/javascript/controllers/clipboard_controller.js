import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "button", "feedback"]

  copy(event) {
    event?.preventDefault()
    const text = this.hasSourceTarget
      ? (this.sourceTarget.value || this.sourceTarget.textContent || "").trim()
      : ""

    if (!text) return

    const onSuccess = () => {
      if (this.hasButtonTarget) {
        const original = this.buttonTarget.dataset.originalLabel || this.buttonTarget.textContent
        this.buttonTarget.dataset.originalLabel = original
        this.buttonTarget.textContent = "コピーしました"
        window.setTimeout(() => {
          this.buttonTarget.textContent = original
        }, 2000)
      }
      if (this.hasFeedbackTarget) {
        this.feedbackTarget.textContent = "共有用URLをコピーしました"
      }
    }

    if (navigator.clipboard && window.isSecureContext) {
      navigator.clipboard.writeText(text).then(onSuccess).catch(() => this.fallbackCopy(text, onSuccess))
    } else {
      this.fallbackCopy(text, onSuccess)
    }
  }

  fallbackCopy(text, onSuccess) {
    const textarea = document.createElement("textarea")
    textarea.value = text
    textarea.setAttribute("readonly", "")
    textarea.style.position = "fixed"
    textarea.style.opacity = "0"
    document.body.appendChild(textarea)
    textarea.select()
    try {
      document.execCommand("copy")
      onSuccess()
    } finally {
      document.body.removeChild(textarea)
    }
  }
}
