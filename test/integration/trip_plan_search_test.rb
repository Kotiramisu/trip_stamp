require "test_helper"

class TripPlanSearchIntegrationTest < ActionDispatch::IntegrationTest
  setup do
    @kyoto = create(:prefecture, name: "京都府")
    @osaka = create(:prefecture, name: "大阪府")
    @kyoto_plan = create(:trip_plan, title: "京都の旅", prefectures: [ @kyoto ])
    @osaka_plan = create(:trip_plan, title: "大阪の旅", prefectures: [ @osaka ])
  end

  test "条件なしなら、全部のプランが表示される" do
    get trip_plans_path

    assert_select "h2", text: "京都の旅"
    assert_select "h2", text: "大阪の旅"
  end

  test "都道府県を選ぶと、その県のプランだけ表示される" do
    get trip_plans_path, params: { prefecture_ids: [ @kyoto.id ] }

    assert_select "h2", text: "京都の旅"
    assert_select "h2", text: "大阪の旅", count: 0
  end

  test "複数の県を選ぶと、どちらかを含むプランが表示される" do
    get trip_plans_path, params: { prefecture_ids: [ @kyoto.id, @osaka.id ] }

    assert_select "h2", text: "京都の旅"
    assert_select "h2", text: "大阪の旅"
  end

  test "検索後も、選んだ県にチェックが残る" do
    get trip_plans_path, params: { prefecture_ids: [ @kyoto.id ] }

    assert_select "input[name='prefecture_ids[]'][value=?][checked]", @kyoto.id.to_s
    assert_select "input[name='prefecture_ids[]'][value=?][checked]", @osaka.id.to_s, count: 0
  end

  test "条件に合うプランが無いと、メッセージが表示される" do
    other = create(:prefecture)

    get trip_plans_path, params: { prefecture_ids: [ other.id ] }

    assert_select "p", text: /条件に合うプランが見つかりませんでした/
  end
end
