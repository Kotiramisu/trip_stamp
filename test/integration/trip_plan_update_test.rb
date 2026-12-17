require "test_helper"

class TripPlanUpdateTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = create(:user)
    @other_user = create(:user)
    @plan = create(:trip_plan, user: @owner, title: "元のタイトル")
  end

  test "投稿者は、今の内容が入った編集画面を開ける" do
    sign_in @owner

    get edit_trip_plan_path(@plan)

    assert_response :success
    assert_select "input[name='trip_plan[title]'][value=?]", "元のタイトル"
  end

  test "投稿者は、プランを更新できる" do
    sign_in @owner

    patch trip_plan_path(@plan), params: { trip_plan: { title: "新しいタイトル", budget: 30000, days: 3, visited_year: 2026, visited_month: 4 } }

    assert_redirected_to trip_plan_path(@plan)
    assert_equal "新しいタイトル", @plan.reload.title
  end

  test "タイトルが空だと更新されず、エラーが表示される" do
    sign_in @owner

    patch trip_plan_path(@plan), params: { trip_plan: { title: "" } }

    assert_response :unprocessable_content
    assert_select "li", "タイトルを入力してください"
    assert_equal "元のタイトル", @plan.reload.title
  end

  test "他人は、編集画面を開けない" do
    sign_in @other_user

    get edit_trip_plan_path(@plan)

    assert_response :not_found
  end

  test "他人は、プランを更新できない" do
    sign_in @other_user

    patch trip_plan_path(@plan), params: { trip_plan: { title: "書き換え" } }

    assert_response :not_found
    assert_equal "元のタイトル", @plan.reload.title
  end

  test "ログインしていないと、編集画面を開けない" do
    get edit_trip_plan_path(@plan)

    assert_redirected_to new_user_session_path
  end

  test "編集ボタンは投稿者だけに表示される" do
    sign_in @owner
    get trip_plan_path(@plan)
    assert_select "a", text: "編集する"

    sign_in @other_user
    get trip_plan_path(@plan)
    assert_select "a", text: "編集する", count: 0
  end
end
