import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["list", "template", "count"]
  static values = { maxParticipants: { type: Number, default: 9 } }

  connect() {
    this.refreshLabelsAndNames()
  }

  addRow(event) {
    event?.preventDefault()
    if (this.currentCount() >= this.maxParticipantsValue) {
      window.alert(`参加者は最大${this.maxParticipantsValue}名までです。`)
      return
    }

    const clone = this.templateTarget.content.cloneNode(true)
    this.listTarget.appendChild(clone)
    this.refreshLabelsAndNames()
  }

  addMember(event) {
    event.preventDefault()
    const btn = event.currentTarget
    const name = btn.dataset.name || ""
    const station = btn.dataset.station || ""

    const rows = this.rows()
    const emptyRow = rows.slice(1).find((row) => {
      const nameInput = row.querySelector('input[name*="[name]"]')
      const stationInput = row.querySelector('input[name*="[station_name]"]')
      return !nameInput?.value.trim() && !stationInput?.value.trim()
    })

    let targetRow = emptyRow
    if (!targetRow) {
      if (this.currentCount() >= this.maxParticipantsValue) {
        window.alert(`参加者は最大${this.maxParticipantsValue}名までです。`)
        return
      }
      const clone = this.templateTarget.content.cloneNode(true)
      this.listTarget.appendChild(clone)
      targetRow = this.rows().at(-1)
    }

    const nameInput = targetRow.querySelector('input[name*="[name]"]')
    const stationInput = targetRow.querySelector('input[name*="[station_name]"]')
    if (nameInput) nameInput.value = name
    if (stationInput) stationInput.value = station

    this.refreshLabelsAndNames()
  }

  removeRow(event) {
    event.preventDefault()
    const row = event.currentTarget.closest("[data-participant-row]")
    if (!row) return
    row.remove()
    this.refreshLabelsAndNames()
  }

  rows() {
    return Array.from(this.listTarget.querySelectorAll("[data-participant-row]"))
  }

  currentCount() {
    return this.rows().length
  }

  refreshLabelsAndNames() {
    const rows = this.rows()
    rows.forEach((row, index) => {
      const label = row.querySelector("[data-participant-label]")
      if (label) {
        label.textContent = index === 0 ? "幹事（あなた）" : `参加者 ${index}`
      }

      row.querySelectorAll("input").forEach((input) => {
        if (input.name) {
          input.name = input.name.replace(/meeting_participants_attributes\]\[\d+\]/, `meeting_participants_attributes][${index}]`)
          input.name = input.name.replace(/meeting_participants_attributes\]\[NEW_RECORD\]/, `meeting_participants_attributes][${index}]`)
        }
      })
    })

    if (this.hasCountTarget) {
      this.countTarget.textContent = `現在 ${rows.length} / ${this.maxParticipantsValue}名`
    }
  }
}
