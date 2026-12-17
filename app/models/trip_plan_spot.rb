class TripPlanSpot < ApplicationRecord
  belongs_to :trip_plan
  belongs_to :spot

  validates :visit_order, presence: true,
                          numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validates :day_number, :stay_duration,
            numericality: { only_integer: true, greater_than_or_equal_to: 1 }, allow_nil: true
  validates :cost, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :transport, length: { maximum: 50 }
end
