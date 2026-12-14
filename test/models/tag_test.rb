require "test_helper"

class TagTest < ActiveSupport::TestCase
  test "名前があれば有効" do
    tag = build(:tag)

    assert tag.valid?
  end

  test "名前が空なら無効" do
    tag = build(:tag, name: "")

    assert tag.invalid?
  end

  test "登録済みの名前は無効" do
    create(:tag, name: "温泉")

    tag = build(:tag, name: "温泉")

    assert tag.invalid?
  end
end
