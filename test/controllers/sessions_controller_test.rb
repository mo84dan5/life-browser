require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "login page" do
    get login_path
    assert_response :success
  end

  test "login with correct password" do
    post login_path, params: { password: "testpassword" }
    assert_redirected_to admin_articles_path
    assert session[:admin_id].present?
  end

  test "login with wrong password" do
    post login_path, params: { password: "wrong" }
    assert_response :unprocessable_entity
  end

  test "login page redirects when already logged in" do
    login_as_admin
    get login_path
    assert_redirected_to admin_articles_path
  end

  test "logout" do
    login_as_admin
    delete logout_path
    assert_redirected_to root_path
    assert_nil session[:admin_id]
  end
end
