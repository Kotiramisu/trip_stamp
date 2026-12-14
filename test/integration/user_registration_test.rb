require "test_helper"

class UserRegistrationTest < ActionDispatch::IntegrationTest
  test "正しい内容を送ると、ユーザーが登録される" do
    assert_difference "User.count", 1 do
      post user_registration_path, params: {
        user: {
          username: "トリスタ太郎",
          email: "new_user@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    assert_redirected_to root_path
    assert_equal "トリスタ太郎", User.last.username
  end

  test "ユーザー名が21文字だと、登録されない" do
    assert_no_difference "User.count" do
      post user_registration_path, params: {
        user: {
          username: "あ" * 21,
          email: "new_user@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    assert_response :unprocessable_content
  end
end
