module Admin
  class ArticlesController < Admin::BaseController
    before_action :set_article, only: [:edit, :update, :destroy, :toggle_status]

    def index
      @articles = Article.recent
      @articles = @articles.search(params[:q]) if params[:q].present?
      @articles = @articles.page(params[:page]).per(20)
    end

    def new
      @article = Article.new(status: "draft")
    end

    def create
      @article = Article.new(article_params)
      if @article.save
        @article.update_tags(params[:article][:tag_list])
        redirect_to admin_articles_path, notice: "記事を作成しました"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @article.update(article_params)
        @article.update_tags(params[:article][:tag_list])
        redirect_to admin_articles_path, notice: "記事を更新しました"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @article.destroy
      redirect_to admin_articles_path, notice: "記事を削除しました"
    end

    def toggle_status
      new_status = @article.draft? ? "published" : "draft"
      @article.update!(status: new_status)
      redirect_to admin_articles_path, notice: "ステータスを変更しました"
    end

    private

    def set_article
      @article = Article.find_by!(slug: params[:slug])
    end

    def article_params
      params.require(:article).permit(:title, :slug, :body, :status)
    end
  end
end
