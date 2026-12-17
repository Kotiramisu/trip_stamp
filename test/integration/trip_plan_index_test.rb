require "test_helper"

class TripPlanIndexTest < ActionDispatch::IntegrationTest
  test "ログインしていなくても、一覧を見られる" do
    create(:trip_plan, title: "金沢の食べ歩き")

    get trip_plans_path

    assert_response :success
    assert_select ".card-title", "金沢の食べ歩き"
  end

  test "投稿がないときは、メッセージを表示する" do
    get trip_plans_path

    assert_select "p", "まだ投稿がありません。"
  end

  test "新しい投稿が先に表示される" do
    create(:trip_plan, title: "古いプラン", created_at: 2.days.ago)
    create(:trip_plan, title: "新しいプラン", created_at: 1.day.ago)

    get trip_plans_path

    assert_select ".card-title" do |titles|
      assert_equal [ "新しいプラン", "古いプラン" ], titles.map(&:text)
    end
  end

  test "10件あると、2ページに分かれる" do
    create_list(:trip_plan, 10)

    get trip_plans_path
    assert_select ".card", 9

    get trip_plans_path(page: 2)
    assert_select ".card", 1
  end
end
