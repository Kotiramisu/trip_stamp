require "test_helper"

class TripPlanCreationTest < ActionDispatch::IntegrationTest
  # テストの中で sign_in を使えるようにする
  include Devise::Test::IntegrationHelpers

  setup do
    @user = create(:user)
    @prefecture = create(:prefecture)
    @valid_params = {
      title: "京都の寺めぐり",
      budget: 30000,
      days: 2,
      visited_year: 2026,
      visited_month: 4,
      body: "楽しかったです。",
      prefecture_ids: [ @prefecture.id ]
    }
  end

  test "ログインしていないと、投稿画面を開けない" do
    get new_trip_plan_path

    assert_redirected_to new_user_session_path
  end

  test "ログインしていれば、投稿できる" do
    sign_in @user

    assert_difference "@user.trip_plans.count", 1 do
      post trip_plans_path, params: { trip_plan: @valid_params }
    end

    assert_redirected_to trip_plan_path(TripPlan.last)
  end

  test "タイトルが空だと投稿されず、エラーが表示される" do
    sign_in @user

    assert_no_difference "TripPlan.count" do
      post trip_plans_path, params: { trip_plan: @valid_params.merge(title: "") }
    end

    assert_response :unprocessable_content
    assert_select "li", "タイトルを入力してください"
  end

  test "他人のuser_idを送っても、自分の投稿になる" do
    other_user = create(:user)
    sign_in @user

    post trip_plans_path, params: { trip_plan: @valid_params.merge(user_id: other_user.id) }

    assert_equal @user, TripPlan.last.user
  end
end
