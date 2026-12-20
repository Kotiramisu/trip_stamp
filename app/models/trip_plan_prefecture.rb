class TripPlanPrefecture < ApplicationRecord
  belongs_to :trip_plan
  belongs_to :prefecture

  # 同じプランに、同じ都道府県を2回付けない
  validates :prefecture_id, uniqueness: { scope: :trip_plan_id }
end
