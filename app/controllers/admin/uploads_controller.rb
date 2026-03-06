module Admin
  class UploadsController < Admin::BaseController
    skip_forgery_protection only: :create

    def create
      result = ImageUploader.new(
        slug: params[:slug],
        file: params[:file]
      ).upload
      render json: result
    rescue ArgumentError => e
      render json: { error: e.message }, status: :bad_request
    end
  end
end
