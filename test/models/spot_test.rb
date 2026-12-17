require "test_helper"

class SpotTest < ActiveSupport::TestCase
  test "名前があれば有効" do
    assert build(:spot).valid?
  end

  test "名前が空だと無効" do
    assert build(:spot, name: "").invalid?
  end

  test "同じ名前は登録できない" do
    create(:spot, name: "清水寺")

    assert build(:spot, name: "清水寺").invalid?
  end
end
