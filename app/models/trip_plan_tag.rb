class TripPlanTag < ApplicationRecord
  belongs_to :trip_plan
  belongs_to :tag

  # 同じプランに、同じタグを2回付けない
  validates :tag_id, uniqueness: { scope: :trip_plan_id }
end
