require "test_helper"

class TripPlanSpotRegistrationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = create(:user)
    sign_in @user
    @plan_params = { title: "京都の旅", budget: "", days: 1, visited_year: 2026, visited_month: 4, prefecture_ids: [ create(:prefecture).id ] }
  end

  test "スポットを入力順に保存し、空の欄は無視して、予算に合計が入る" do
    spots = {
      "0" => { spot_name: "清水寺", cost: 500 },
      "1" => { spot_name: "八坂神社", transport: "バス", transport_cost: 230 },
      "2" => { spot_name: "", cost: "" }
    }

    assert_difference "TripPlanSpot.count", 2 do
      post trip_plans_path, params: { trip_plan: @plan_params.merge(trip_plan_spots_attributes: spots) }
    end

    plan = TripPlan.last
    assert_equal [ "清水寺", "八坂神社" ], plan.spots.map(&:name)
    assert_equal 730, plan.budget

    get trip_plan_path(plan)
    assert_select "div", text: "2. 八坂神社"
  end

  test "同じ名前のスポットは、使い回す" do
    create(:spot, name: "清水寺")

    assert_no_difference "Spot.count" do
      post trip_plans_path, params: { trip_plan: @plan_params.merge(budget: 1000, trip_plan_spots_attributes: { "0" => { spot_name: "清水寺" } }) }
    end
  end

  test "編集で、スポットを削除できる" do
    plan = create(:trip_plan, user: @user)
    record = create(:trip_plan_spot, trip_plan: plan)

    assert_difference "TripPlanSpot.count", -1 do
      patch trip_plan_path(plan), params: { trip_plan: { trip_plan_spots_attributes: { "0" => { id: record.id, _destroy: "1" } } } }
    end
  end

  test "費用だけ入力してスポット名が空だと、エラーになる" do
    assert_no_difference "TripPlan.count" do
      post trip_plans_path, params: { trip_plan: @plan_params.merge(trip_plan_spots_attributes: { "0" => { spot_name: "", cost: 500 } }) }
    end

    assert_select "li", "スポット名を入力してください"
  end
end
