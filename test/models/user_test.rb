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

  test "ユーザー名が20文字なら有効" do
    user = build(:user, username: "あ" * 20)

    assert user.valid?
  end

  test "ユーザー名が21文字なら無効" do
    user = build(:user, username: "あ" * 21)

    assert user.invalid?
  end

  test "メールアドレスが空なら無効" do
    user = build(:user, email: "")

    assert user.invalid?
  end

  test "パスワードが5文字なら無効" do
    user = build(:user, password: "a" * 5)

    assert user.invalid?
  end

  test "保存すると、ユーザー名が記録され、パスワードは暗号化される" do
    user = create(:user, username: "保存太郎", password: "password123")

    saved_user = User.find(user.id)

    assert_equal "保存太郎", saved_user.username
    assert_not_equal "password123", saved_user.encrypted_password
    assert saved_user.valid_password?("password123")
  end

  test "登録済みのメールアドレスは無効" do
    create(:user, email: "same@example.com")

    user = build(:user, email: "same@example.com")

    assert user.invalid?
  end

  test "大文字と小文字だけが違うメールアドレスも無効" do
    create(:user, email: "same@example.com")

    user = build(:user, email: "SAME@example.com")

    assert user.invalid?
  end
end
