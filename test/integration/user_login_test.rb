require "test_helper"

class UserLoginTest < ActionDispatch::IntegrationTest
  setup do
    @user = create(:user)
  end

  test "正しいパスワードならログインできる" do
    post user_session_path, params: { user: { email: @user.email, password: "password123" } }

    assert_redirected_to root_path
    follow_redirect!
    assert_select "button", "ログアウト"
  end

  test "違うパスワードならログインできない" do
    post user_session_path, params: { user: { email: @user.email, password: "wrong_password" } }

    assert_response :unprocessable_content
    assert_select "button", text: "ログアウト", count: 0
  end

  test "ログアウトすると、ログインのリンクが表示される" do
    post user_session_path, params: { user: { email: @user.email, password: "password123" } }

    delete destroy_user_session_path

    assert_redirected_to root_path
    follow_redirect!
    assert_select "a", "ログイン"
  end
end
