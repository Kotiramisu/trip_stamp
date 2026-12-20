require "test_helper"

class TripPlanTagTest < ActiveSupport::TestCase
  test "プランとタグが揃っていれば有効" do
    assert build(:trip_plan_tag).valid?
  end

  test "同じプランに同じタグは2回付けられない" do
    record = create(:trip_plan_tag)

    assert build(:trip_plan_tag, trip_plan: record.trip_plan, tag: record.tag).invalid?
  end

  test "1つのプランに複数のタグを付けられる" do
    plan = create(:trip_plan)
    plan.tags = create_list(:tag, 2)

    assert_equal 2, plan.reload.tags.count
  end

  test "タグは付けなくてもプランは有効" do
    assert build(:trip_plan, tags: []).valid?
  end

  test "プランを削除すると、つなぎの行も消えてタグは残る" do
    plan = create(:trip_plan)
    plan.tags = [ create(:tag) ]

    assert_difference "TripPlanTag.count", -1 do
      assert_no_difference "Tag.count" do
        plan.reload.destroy!
      end
    end
  end
end
