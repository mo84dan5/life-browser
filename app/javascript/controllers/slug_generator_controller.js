import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["title", "slug"]

  connect() {
    this.autoGenerate = !this.slugTarget.value
  }

  generate() {
    if (!this.autoGenerate) return
    this.slugTarget.value = this.parameterize(this.titleTarget.value)
  }

  regenerate() {
    this.autoGenerate = true
    this.slugTarget.value = this.parameterize(this.titleTarget.value)
  }

  parameterize(str) {
    const ascii = str.replace(/[^\x00-\x7F]/g, "")
    if (ascii.trim()) {
      return ascii.trim().toLowerCase()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-+|-+$/g, "")
        .substring(0, 100)
    }
    return `post-${Date.now()}`
  }
}
