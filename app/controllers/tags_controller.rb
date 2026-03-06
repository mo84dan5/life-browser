class TagsController < ApplicationController
  def index
    @tags = Tag.with_article_count
  end

  def show
    @tag = Tag.find_by!(name: params[:name])
    @articles = @tag.articles.published.recent.page(params[:page]).per(10)
  end
end
