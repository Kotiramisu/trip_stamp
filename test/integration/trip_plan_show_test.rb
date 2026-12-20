require "test_helper"

class TripPlanShowTest < ActionDispatch::IntegrationTest
  test "ログインしていなくても、詳細を見られる" do
    plan = create(:trip_plan, title: "金沢の食べ歩き", budget: 45000, days: 3)

    get trip_plan_path(plan)

    assert_response :success
    assert_select "h1", "金沢の食べ歩き"
    assert_select ".info-card-value", "45,000円"
    assert_select ".info-card-value", "3日間"
  end

  test "感想が空のときは、メッセージを表示する" do
    plan = create(:trip_plan, body: "")

    get trip_plan_path(plan)

    assert_select "p", "感想はまだ書かれていません。"
  end

  test "存在しないプランは、404になる" do
    get trip_plan_path(id: 0)

    assert_response :not_found
  end

  test "感想に書かれたスクリプトは、実行される形で表示しない" do
    plan = create(:trip_plan, body: "<script>alert('x')</script>安全な本文")

    get trip_plan_path(plan)

    assert_select "p script", 0
  end
end
