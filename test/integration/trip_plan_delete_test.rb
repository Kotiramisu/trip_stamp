require "test_helper"

class TripPlanDeleteTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = create(:user)
    @other_user = create(:user)
    @plan = create(:trip_plan, user: @owner)
  end

  test "投稿者は、プランを削除できる" do
    sign_in @owner

    assert_difference "TripPlan.count", -1 do
      delete trip_plan_path(@plan)
    end

    assert_redirected_to trip_plans_path
  end

  test "他人は、プランを削除できない" do
    sign_in @other_user

    assert_no_difference "TripPlan.count" do
      delete trip_plan_path(@plan)
    end

    assert_response :not_found
  end

  test "ログインしていないと、削除できない" do
    assert_no_difference "TripPlan.count" do
      delete trip_plan_path(@plan)
    end

    assert_redirected_to new_user_session_path
  end

  test "削除ボタンは投稿者だけに表示される" do
    sign_in @owner
    get trip_plan_path(@plan)
    assert_select "button", text: "削除する"

    sign_in @other_user
    get trip_plan_path(@plan)
    assert_select "button", text: "削除する", count: 0
  end
end
