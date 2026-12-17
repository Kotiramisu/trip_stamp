class TripPlan < ApplicationRecord
  belongs_to :user
  has_many :trip_plan_spots, -> { order(:visit_order) }, dependent: :destroy
  has_many :spots, through: :trip_plan_spots

  validates :title, presence: true, length: { maximum: 50 }
  validates :budget, presence: true,
                     numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :days, presence: true,
                   numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validates :visited_year, presence: true,
                           numericality: { only_integer: true, greater_than_or_equal_to: 2000 }
  validates :visited_month, presence: true,
                            inclusion: { in: 1..12 }
  validates :body, length: { maximum: 2000 }
end
