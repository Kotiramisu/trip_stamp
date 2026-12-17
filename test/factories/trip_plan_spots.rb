FactoryBot.define do
  factory :trip_plan_spot do
    trip_plan
    spot
    visit_order { 1 }
  end
end
