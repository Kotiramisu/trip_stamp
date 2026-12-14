require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "ユーザー名・メール・パスワードがあれば有効" do
    user = build(:user)

    assert user.valid?
  end

  test "ユーザー名が空なら無効" do
    user = build(:user, username: "")

    assert user.invalid?
  end
end
