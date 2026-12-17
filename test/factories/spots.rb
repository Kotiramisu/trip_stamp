FactoryBot.define do
  factory :spot do
    sequence(:name) { |n| "スポット#{n}" }
  end
end
