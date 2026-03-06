class ArticlesController < ApplicationController
  def index
    @articles = Article.published.recent
    @articles = @articles.search(params[:q]) if params[:q].present?
    @articles = @articles.tagged_with(params[:tag]) if params[:tag].present?
    @articles = @articles.page(params[:page]).per(10)
    @tags = Tag.with_article_count
  end

  def show
    @article = if admin_signed_in?
                 Article.find_by!(slug: params[:slug])
               else
                 Article.published.find_by!(slug: params[:slug])
               end
    renderer = MarkdownRenderer.new(@article.body)
    @rendered_body = renderer.to_html
    @toc = renderer.toc
  end
end
