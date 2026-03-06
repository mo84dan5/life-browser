module Admin
  class PreviewsController < Admin::BaseController
    skip_forgery_protection only: :create

    def create
      renderer = MarkdownRenderer.new(params[:body])
      render html: renderer.to_html
    end
  end
end
