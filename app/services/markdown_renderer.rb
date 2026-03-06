class MarkdownRenderer
  def initialize(text)
    @text = text || ""
  end

  def to_html
    renderer = RougeRenderer.new(with_toc_data: true)
    markdown = Redcarpet::Markdown.new(renderer, extensions)
    markdown.render(@text).html_safe
  end

  def toc
    renderer = Redcarpet::Render::HTML_TOC.new(nesting_level: 2..4)
    markdown = Redcarpet::Markdown.new(renderer, extensions)
    markdown.render(@text).html_safe
  end

  private

  def extensions
    {
      fenced_code_blocks: true,
      tables: true,
      autolink: true,
      strikethrough: true,
      highlight: true,
      footnotes: true,
      space_after_headers: true,
      no_intra_emphasis: true,
      lax_spacing: true
    }
  end
end
