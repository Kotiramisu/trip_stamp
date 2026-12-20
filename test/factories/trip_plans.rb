FactoryBot.define do
  factory :trip_plan do
    title { "京都の寺めぐり1泊2日" }
    budget { 30000 }
    days { 2 }
    visited_year { 2026 }
    visited_month { 4 }
    body { "朝早くに回ると空いていました。" }
    prefectures { build_list(:prefecture, 1) }
    # プランを作るとき、持ち主のユーザーも一緒に用意する
    user
  end
end
