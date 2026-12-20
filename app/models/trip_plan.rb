class TripPlan < ApplicationRecord
  belongs_to :user
  has_many :trip_plan_spots, -> { order(:visit_order) }, dependent: :destroy
  has_many :spots, through: :trip_plan_spots
  has_many :trip_plan_prefectures, dependent: :destroy
  has_many :prefectures, through: :trip_plan_prefectures
  has_many :trip_plan_tags, dependent: :destroy
  has_many :tags, through: :trip_plan_tags

  # プランと一緒にスポットも保存する。何も書かれていない新しい欄は無視する
  accepts_nested_attributes_for :trip_plan_spots, allow_destroy: true,
    reject_if: ->(attributes) { attributes["id"].blank? && attributes.except("_destroy").values.all?(&:blank?) }

  before_validation :number_spots, :fill_budget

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
  validates :prefectures, presence: true

  # 選んだ都道府県のどれか1つでも含むプランに絞る（未選択なら絞らない）
  scope :by_prefectures, ->(ids) {
    ids = Array(ids).compact_blank
    ids.empty? ? all : where(id: TripPlanPrefecture.where(prefecture_id: ids).select(:trip_plan_id))
  }

  private

  # 削除予定ではないスポットだけを取り出す
  def active_spots
    trip_plan_spots.reject(&:marked_for_destruction?)
  end

  # フォームに並んだ順に、訪問順を1, 2, 3…と振る
  def number_spots
    active_spots.each.with_index(1) { |record, order| record.visit_order = order }
  end

  # 予算が空欄なら、スポット費用の合計を入れる
  def fill_budget
    costs = active_spots.flat_map { |record| [ record.cost, record.transport_cost ] }.compact
    self.budget = costs.sum if budget.blank? && costs.any?
  end
end
