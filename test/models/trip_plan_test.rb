require "test_helper"

class TripPlanTest < ActiveSupport::TestCase
  test "必要な項目があれば有効" do
    assert build(:trip_plan).valid?
  end

  test "本文が空でも有効" do
    assert build(:trip_plan, body: "").valid?
  end

  test "タイトルが空なら無効" do
    assert build(:trip_plan, title: "").invalid?
  end

  test "予算がマイナスなら無効" do
    assert build(:trip_plan, budget: -1).invalid?
  end

  test "日数が0なら無効" do
    assert build(:trip_plan, days: 0).invalid?
  end

  test "訪問した月が13なら無効" do
    assert build(:trip_plan, visited_month: 13).invalid?
  end

  test "ユーザーがいなければ無効" do
    assert build(:trip_plan, user: nil).invalid?
  end

  test "ユーザーを削除すると、そのプランも削除される" do
    plan = create(:trip_plan)

    assert_difference "TripPlan.count", -1 do
      plan.user.destroy
    end
  end

  test "都道府県が1つもないと無効" do
    assert build(:trip_plan, prefectures: []).invalid?
  end

  test "by_prefectures: 選んだ都道府県を含むプランだけに絞れる" do
    kyoto = create(:prefecture)
    osaka = create(:prefecture)
    kyoto_plan = create(:trip_plan, prefectures: [ kyoto ])
    both_plan = create(:trip_plan, prefectures: [ kyoto, osaka ])
    osaka_plan = create(:trip_plan, prefectures: [ osaka ])

    result = TripPlan.by_prefectures([ kyoto.id ])

    assert_equal [ kyoto_plan, both_plan ].sort_by(&:id), result.sort_by(&:id)
    assert_not_includes result, osaka_plan
  end

  test "by_prefectures: 複数選んでも、同じプランが重複しない" do
    kyoto = create(:prefecture)
    osaka = create(:prefecture)
    both_plan = create(:trip_plan, prefectures: [ kyoto, osaka ])

    assert_equal [ both_plan ], TripPlan.by_prefectures([ kyoto.id, osaka.id ]).to_a
  end

  test "by_prefectures: 未選択なら全件返す" do
    create_list(:trip_plan, 2)

    assert_equal 2, TripPlan.by_prefectures([ "" ]).count
  end

  test "by_tags: 選んだタグを含むプランだけに絞れる" do
    tag_a = create(:tag)
    tag_b = create(:tag)
    plan_a = create(:trip_plan)
    plan_a.tags = [ tag_a ]
    plan_b = create(:trip_plan)
    plan_b.tags = [ tag_b ]

    assert_equal [ plan_a ], TripPlan.by_tags([ tag_a.id ]).to_a
  end

  test "by_tags: 未選択なら全件返す" do
    create_list(:trip_plan, 2)

    assert_equal 2, TripPlan.by_tags([ "" ]).count
  end

    test "by_budget: 指定金額以下のプランだけに絞れる" do
    cheap = create(:trip_plan, budget: 10_000)
    just = create(:trip_plan, budget: 30_000)
    create(:trip_plan, budget: 30_001)

    assert_equal [ cheap, just ].sort_by(&:id), TripPlan.by_budget("30000").sort_by(&:id)
  end

  test "by_budget: overを選ぶと、8万円を超えるプランだけ出る" do
    create(:trip_plan, budget: 80_000)
    expensive = create(:trip_plan, budget: 80_001)

    assert_equal [ expensive ], TripPlan.by_budget("over").to_a
  end

  test "by_budget: 未指定なら全件返す" do
    create_list(:trip_plan, 2)

    assert_equal 2, TripPlan.by_budget("").count
  end

  test "by_days: 日数が一致するプランに絞れる" do
    two = create(:trip_plan, days: 2)
    create(:trip_plan, days: 3)

    assert_equal [ two ], TripPlan.by_days("2").to_a
  end

  test "by_days: 4日以上を選ぶと、4日以上のプランが全部出る" do
    create(:trip_plan, days: 3)
    four = create(:trip_plan, days: 4)
    ten = create(:trip_plan, days: 10)

    assert_equal [ four, ten ].sort_by(&:id), TripPlan.by_days("4").sort_by(&:id)
  end

  test "by_days: 未指定なら全件返す" do
    create_list(:trip_plan, 2)

    assert_equal 2, TripPlan.by_days("").count
  end

  test "画像は、なくても有効" do
    assert build(:trip_plan).valid?
  end

  test "JPEG画像を付けられる" do
    plan = build(:trip_plan)
    plan.image.attach(io: StringIO.new("dummy"), filename: "a.jpg", content_type: "image/jpeg")

    assert plan.valid?
  end

  test "画像以外のファイルは無効" do
    plan = build(:trip_plan)
    plan.image.attach(io: StringIO.new("dummy"), filename: "a.pdf", content_type: "application/pdf")

    assert plan.invalid?
    assert_includes plan.errors[:image], "はJPEG・PNG・WebPの形式にしてください"
  end

  test "5MBを超える画像は無効" do
    plan = build(:trip_plan)
    plan.image.attach(io: StringIO.new("a" * (5.megabytes + 1)), filename: "big.png", content_type: "image/png")

    assert plan.invalid?
    assert_includes plan.errors[:image], "は5MB以下にしてください"
  end
end
