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

  test "タグで絞り込める" do
    gourmet = create(:tag, name: "グルメ")
    nature = create(:tag, name: "自然")
    @kyoto_plan.tags = [ gourmet ]
    @osaka_plan.tags = [ nature ]

    get trip_plans_path, params: { tag_ids: [ gourmet.id ] }

    assert_select "h2", text: "京都の旅"
    assert_select "h2", text: "大阪の旅", count: 0
  end

  test "予算で絞り込める" do
    @kyoto_plan.update!(budget: 20_000)
    @osaka_plan.update!(budget: 50_000)

    get trip_plans_path, params: { budget: 30_000 }

    assert_select "h2", text: "京都の旅"
    assert_select "h2", text: "大阪の旅", count: 0
  end

  test "予算でoverを選ぶと、8万円を超えるプランだけ表示される" do
    @osaka_plan.update!(budget: 90_000)

    get trip_plans_path, params: { budget: "over" }

    assert_select "h2", text: "大阪の旅"
    assert_select "h2", text: "京都の旅", count: 0
  end

  test "日数で絞り込める" do
    @kyoto_plan.update!(days: 1)
    @osaka_plan.update!(days: 3)

    get trip_plans_path, params: { days: 1 }

    assert_select "h2", text: "京都の旅"
    assert_select "h2", text: "大阪の旅", count: 0
  end

  test "複数の条件は、すべてに合うプランだけが表示される" do
    @kyoto_plan.update!(budget: 20_000)
    @osaka_plan.update!(budget: 20_000)

    get trip_plans_path, params: { prefecture_ids: [ @kyoto.id ], budget: 30_000 }

    assert_select "h2", text: "京都の旅"
    assert_select "h2", text: "大阪の旅", count: 0
  end

  test "予算だけで検索して0件のときも、見つからないメッセージが表示される" do
    @kyoto_plan.update!(budget: 50_000)
    @osaka_plan.update!(budget: 50_000)

    get trip_plans_path, params: { budget: 10_000 }

    assert_select "p", text: /条件に合うプランが見つかりませんでした/
  end

  test "検索後も、予算と日数の選択が残る" do
    get trip_plans_path, params: { budget: 30_000, days: 2 }

    assert_select "select[name=budget] option[selected][value='30000']"
    assert_select "select[name=days] option[selected][value='2']"
  end
end
