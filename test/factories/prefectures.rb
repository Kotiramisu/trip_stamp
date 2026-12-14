FactoryBot.define do
  factory :prefecture do
    # テストで作るたびに違う名前になる
    sequence(:name) { |n| "テスト県#{n}" }
  end
end
