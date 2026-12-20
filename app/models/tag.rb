class Tag < ApplicationRecord
  has_many :trip_plan_tags, dependent: :restrict_with_error
  has_many :trip_plans, through: :trip_plan_tags
  has_many :trip_plan_tags, dependent: :destroy
  has_many :tags, through: :trip_plan_tags

  # タグ名は入力必須で、同じ名前は登録できない
  validates :name, presence: true, uniqueness: true
end
