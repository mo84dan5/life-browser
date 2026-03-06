import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "output"]

  connect() {
    this.timeout = null
    if (this.inputTarget.value) {
      this.preview()
    }
  }

  preview() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.fetchPreview(), 300)
  }

  async fetchPreview() {
    const body = this.inputTarget.value
    if (!body.trim()) {
      this.outputTarget.innerHTML = ""
      return
    }

    try {
      const token = document.querySelector('meta[name="csrf-token"]')?.content
      const response = await fetch("/admin/preview", {
        method: "POST",
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
          "X-CSRF-Token": token
        },
        body: `body=${encodeURIComponent(body)}`
      })
      if (response.ok) {
        this.outputTarget.innerHTML = await response.text()
        // Re-render KaTeX and Mermaid
        if (typeof renderMathInElement === "function") {
          renderMathInElement(this.outputTarget, {
            delimiters: [
              { left: "$$", right: "$$", display: true },
              { left: "$", right: "$", display: false }
            ]
          })
        }
        if (typeof mermaid !== "undefined") {
          mermaid.run({ nodes: this.outputTarget.querySelectorAll(".mermaid") })
        }
      }
    } catch (e) {
      console.error("Preview error:", e)
    }
  }
}
