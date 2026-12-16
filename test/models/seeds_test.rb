require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  test "初期データを2回投入しても重複しない" do
    load Rails.root.join("db/seeds.rb")

    assert_equal 47, Prefecture.count
    assert_equal 23, Tag.count

    assert_no_difference [ "Prefecture.count", "Tag.count" ] do
      load Rails.root.join("db/seeds.rb")
    end
  end
end
