require "test_helper"

class TripPlanTagIntegrationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = create(:user)
    @tags = create_list(:tag, 4)
    @plan_params = {
      title: "旅のテスト", budget: 1000, days: 1, visited_year: 2026, visited_month: 4,
      prefecture_ids: [ create(:prefecture).id ]
    }
  end

  test "投稿画面に、タグの選択肢が表示される" do
    sign_in @user

    get new_trip_plan_path

    assert_select "input[name='trip_plan[tag_ids][]'][value=?]", @tags.first.id.to_s
  end

  test "タグを複数選んで投稿できる" do
    sign_in @user

    post trip_plans_path, params: { trip_plan: @plan_params.merge(tag_ids: [ "", @tags[0].id, @tags[1].id ]) }

    assert_equal [ @tags[0].id, @tags[1].id ].sort, TripPlan.last.tag_ids.sort
  end

  test "タグを選ばなくても投稿できる" do
    sign_in @user

    assert_difference "TripPlan.count", 1 do
      post trip_plans_path, params: { trip_plan: @plan_params.merge(tag_ids: [ "" ]) }
    end
  end

  test "編集で、タグをすべて外せる" do
    sign_in @user
    plan = create(:trip_plan, user: @user)
    plan.tags = [ @tags.first ]

    patch trip_plan_path(plan), params: { trip_plan: { tag_ids: [ "" ] } }

    assert_empty plan.reload.tags
  end

  test "詳細画面に、タグが表示される" do
    plan = create(:trip_plan)
    plan.tags = [ @tags[0], @tags[1] ]

    get trip_plan_path(plan)

    assert_select ".pill", text: @tags[0].name
    assert_select ".pill", text: @tags[1].name
  end

  test "一覧には、タグが3つまで表示され、残りは数で表示される" do
    plan = create(:trip_plan)
    plan.tags = @tags

    get trip_plans_path

    assert_select ".pill-sm", 4
    assert_select ".pill-sm", text: "+1"
  end
end
