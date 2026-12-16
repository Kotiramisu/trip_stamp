class TripPlan < ApplicationRecord
  belongs_to :user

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
