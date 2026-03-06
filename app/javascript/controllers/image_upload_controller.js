import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["editor"]
  static values = { slug: String }

  dragover(event) {
    event.preventDefault()
  }

  drop(event) {
    event.preventDefault()
    const files = event.dataTransfer.files
    for (const file of files) {
      if (file.type.startsWith("image/")) {
        this.uploadFile(file)
      }
    }
  }

  paste(event) {
    const items = event.clipboardData?.items
    if (!items) return

    for (const item of items) {
      if (item.type.startsWith("image/")) {
        event.preventDefault()
        this.uploadFile(item.getAsFile())
      }
    }
  }

  async uploadFile(file) {
    const editor = this.editorTarget
    const start = editor.selectionStart
    const placeholder = `![Uploading ${file.name}...]()`
    this.insertText(editor, placeholder)

    const slug = this.slugValue || document.querySelector("[name='article[slug]']")?.value || `tmp-${Date.now()}`
    const formData = new FormData()
    formData.append("file", file)
    formData.append("slug", slug)

    try {
      const token = document.querySelector('meta[name="csrf-token"]')?.content
      const response = await fetch("/admin/uploads", {
        method: "POST",
        headers: { "X-CSRF-Token": token },
        body: formData
      })

      if (response.ok) {
        const data = await response.json()
        const markdown = `![${data.filename}](${data.url})`
        editor.value = editor.value.replace(placeholder, markdown)
        editor.dispatchEvent(new Event("input"))
      } else {
        const data = await response.json()
        editor.value = editor.value.replace(placeholder, `<!-- Upload failed: ${data.error} -->`)
      }
    } catch (e) {
      editor.value = editor.value.replace(placeholder, `<!-- Upload failed: ${e.message} -->`)
    }
  }

  insertText(editor, text) {
    const start = editor.selectionStart
    const before = editor.value.substring(0, start)
    const after = editor.value.substring(editor.selectionEnd)
    editor.value = before + text + after
    editor.selectionStart = editor.selectionEnd = start + text.length
    editor.focus()
  }
}
