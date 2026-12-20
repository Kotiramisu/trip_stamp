require "test_helper"

class TripPlanTest < ActiveSupport::TestCase
  test "必要な項目があれば有効" do
    assert build(:trip_plan).valid?
  end

  test "本文が空でも有効" do
    assert build(:trip_plan, body: "").valid?
  end

  test "タイトルが空なら無効" do
    assert build(:trip_plan, title: "").invalid?
  end

  test "予算がマイナスなら無効" do
    assert build(:trip_plan, budget: -1).invalid?
  end

  test "日数が0なら無効" do
    assert build(:trip_plan, days: 0).invalid?
  end

  test "訪問した月が13なら無効" do
    assert build(:trip_plan, visited_month: 13).invalid?
  end

  test "ユーザーがいなければ無効" do
    assert build(:trip_plan, user: nil).invalid?
  end

  test "ユーザーを削除すると、そのプランも削除される" do
    plan = create(:trip_plan)

    assert_difference "TripPlan.count", -1 do
      plan.user.destroy
    end
  end

  test "都道府県が1つもないと無効" do
    assert build(:trip_plan, prefectures: []).invalid?
  end
end
