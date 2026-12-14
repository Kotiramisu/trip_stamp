FactoryBot.define do
  factory :tag do
    # テストで作るたびに、タグ1、タグ2…と違う名前になる
    sequence(:name) { |n| "タグ#{n}" }
  end
end
