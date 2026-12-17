class Spot < ApplicationRecord
  has_many :trip_plan_spots, dependent: :restrict_with_error
  has_many :trip_plans, through: :trip_plan_spots

  validates :name, presence: true, uniqueness: true, length: { maximum: 100 }
end
