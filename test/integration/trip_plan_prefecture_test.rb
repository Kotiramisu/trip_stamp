require "test_helper"

class TripPlanPrefectureIntegrationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = create(:user)
    @first = create(:prefecture)
    @second = create(:prefecture)
    @plan_params = { title: "旅のテスト", budget: 1000, days: 1, visited_year: 2026, visited_month: 4 }
  end

    test "投稿画面に、地方のボタンが表示される" do
    sign_in @user

    get new_trip_plan_path

    Prefecture::REGIONS.each_key do |region|
      assert_select "button.dropdown-toggle", text: region
    end
  end

  test "都道府県を複数選んで投稿できる" do
    sign_in @user

    post trip_plans_path, params: { trip_plan: @plan_params.merge(prefecture_ids: [ "", @first.id, @second.id ]) }

    assert_equal [ @first.id, @second.id ].sort, TripPlan.last.prefecture_ids.sort
  end

  test "都道府県を選ばないと、投稿されずエラーが表示される" do
    sign_in @user

    assert_no_difference "TripPlan.count" do
      post trip_plans_path, params: { trip_plan: @plan_params.merge(prefecture_ids: [ "" ]) }
    end

    assert_select "li", "都道府県を入力してください"
  end

  test "編集で、都道府県をすべて外そうとすると更新されない" do
    sign_in @user
    plan = create(:trip_plan, user: @user)
    count = plan.prefectures.count

    patch trip_plan_path(plan), params: { trip_plan: { prefecture_ids: [ "" ] } }

    assert_response :unprocessable_content
    assert_equal count, plan.reload.prefectures.count
  end

  test "詳細画面に、都道府県が丸いラベルで表示される" do
    plan = create(:trip_plan)
    plan.prefectures = [ @first, @second ]

    get trip_plan_path(plan)

    assert_select ".pill", 2
    assert_select ".pill", text: @first.name
  end

  test "一覧には、最初の都道府県と残りの数が表示される" do
    plan = create(:trip_plan)
    plan.prefectures = [ @first, @second ]

    get trip_plans_path

    assert_select ".badge", text: /#{@first.name}ほか1/
  end
end
