class TripPlanTag < ApplicationRecord
  belongs_to :trip_plan
  belongs_to :tag
end
