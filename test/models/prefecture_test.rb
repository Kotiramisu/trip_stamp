require "test_helper"

class PrefectureTest < ActiveSupport::TestCase
  test "名前があれば有効" do
    prefecture = build(:prefecture)

    assert prefecture.valid?
  end

  test "名前が空なら無効" do
    prefecture = build(:prefecture, name: "")

    assert prefecture.invalid?
  end

  test "登録済みの名前は無効" do
    create(:prefecture, name: "東京都")

    prefecture = build(:prefecture, name: "東京都")

    assert prefecture.invalid?
  end
end
