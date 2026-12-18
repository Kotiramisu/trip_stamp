require "test_helper"

class TripPlanSpotTest < ActiveSupport::TestCase
  test "訪問順があれば、他の項目は空でも有効" do
    assert build(:trip_plan_spot).valid?
  end

  test "訪問順が空だと無効" do
    assert build(:trip_plan_spot, visit_order: nil).invalid?
  end

  test "費用がマイナスだと無効" do
    assert build(:trip_plan_spot, cost: -1).invalid?
  end

  test "スポットは訪問順に並ぶ" do
    plan = create(:trip_plan)
    second = create(:spot)
    first = create(:spot)
    create(:trip_plan_spot, trip_plan: plan, spot: second, visit_order: 2)
    create(:trip_plan_spot, trip_plan: plan, spot: first, visit_order: 1)

    assert_equal [ first, second ], plan.spots.to_a
  end

  test "プランを削除すると、つなぎの行も消えてスポットは残る" do
    record = create(:trip_plan_spot)

    assert_difference "TripPlanSpot.count", -1 do
      assert_no_difference "Spot.count" do
        record.trip_plan.reload.destroy!
      end
    end
  end
end
