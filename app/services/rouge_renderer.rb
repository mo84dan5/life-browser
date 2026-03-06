class RougeRenderer < Redcarpet::Render::HTML
  def block_code(code, language)
    if language == "mermaid"
      %(<pre class="mermaid">#{ERB::Util.html_escape(code)}</pre>)
    else
      lexer = Rouge::Lexer.find_fancy(language, code) || Rouge::Lexers::PlainText
      formatter = Rouge::Formatters::HTMLLegacy.new(css_class: "highlight")
      formatter.format(lexer.lex(code))
    end
  end
end
