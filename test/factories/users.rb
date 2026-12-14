FactoryBot.define do
  factory :user do
    username { "トリスタ太郎" }

    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
  end
end
