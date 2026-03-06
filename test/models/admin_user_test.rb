require "test_helper"

class AdminUserTest < ActiveSupport::TestCase
  test "uses admins table" do
    assert_equal "admins", AdminUser.table_name
  end

  test "has_secure_password" do
    admin = AdminUser.new(password: "securepassword")
    assert admin.authenticate("securepassword")
    assert_not admin.authenticate("wrongpassword")
  end
end
