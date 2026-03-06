class SessionsController < ApplicationController
  def new
    redirect_to admin_articles_path if admin_signed_in?
  end

  def create
    admin = AdminUser.first
    if admin&.authenticate(params[:password])
      session[:admin_id] = admin.id
      redirect_to admin_articles_path, notice: "ログインしました"
    else
      flash.now[:alert] = "パスワードが正しくありません"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session.delete(:admin_id)
    redirect_to root_path, notice: "ログアウトしました"
  end
end
