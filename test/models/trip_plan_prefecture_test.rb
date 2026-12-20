require "test_helper"

class TripPlanPrefectureTest < ActiveSupport::TestCase
  test "プランと都道府県が揃っていれば有効" do
    assert build(:trip_plan_prefecture).valid?
  end

  test "同じプランに同じ都道府県は2回付けられない" do
    record = create(:trip_plan_prefecture)

    assert build(:trip_plan_prefecture, trip_plan: record.trip_plan, prefecture: record.prefecture).invalid?
  end

  test "1つのプランに複数の都道府県を付けられる" do
    plan = create(:trip_plan)
    plan.prefectures = create_list(:prefecture, 2)

    assert_equal 2, plan.reload.prefectures.count
  end

  test "プランを削除すると、つなぎの行も消えて都道府県は残る" do
    record = create(:trip_plan_prefecture)

    assert_difference "TripPlanPrefecture.count", -1 do
      assert_no_difference "Prefecture.count" do
        record.trip_plan.reload.destroy!
      end
    end
  end
end
