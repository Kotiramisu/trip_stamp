class TripPlan < ApplicationRecord
  belongs_to :user
  has_many :trip_plan_spots, -> { order(:visit_order) }, dependent: :destroy
  has_many :spots, through: :trip_plan_spots
  has_many :trip_plan_prefectures, dependent: :destroy
  has_many :prefectures, through: :trip_plan_prefectures
  has_many :trip_plan_tags, dependent: :destroy
  has_many :tags, through: :trip_plan_tags
  has_one_attached :image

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
  validate :validate_image

  # 選んだ都道府県のどれか1つでも含むプランに絞る（未選択なら絞らない）
  scope :by_prefectures, ->(ids) {
    ids = Array(ids).compact_blank
    ids.empty? ? all : where(id: TripPlanPrefecture.where(prefecture_id: ids).select(:trip_plan_id))
  }

  # 選んだタグのどれか1つでも含むプランに絞る（未選択なら絞らない）
  scope :by_tags, ->(ids) {
    ids = Array(ids).compact_blank
    ids.empty? ? all : where(id: TripPlanTag.where(tag_id: ids).select(:trip_plan_id))
  }

  # 予算で絞る。数字なら「その金額以下」、"over"なら「BUDGET_STEP_MAXより上」（未指定なら絞らない）
  BUDGET_STEP_MAX = 80_000
  scope :by_budget, ->(value) {
    if value.blank? then all
    elsif value.to_s == "over" then where("budget > ?", BUDGET_STEP_MAX)
    else where(budget: ..value.to_i)
    end
  }

  # 旅行日数で絞る。LONG_DAYS日以上は「長め」としてまとめる（未指定なら絞らない）
  LONG_DAYS = 4
  scope :by_days, ->(days) {
    if days.blank? then all
    elsif days.to_i >= LONG_DAYS then where(days: LONG_DAYS..)
    else where(days: days.to_i)
    end
  }

  private
  
    IMAGE_TYPES = %w[image/jpeg image/png image/webp].freeze
  MAX_IMAGE_SIZE = 5.megabytes

  # 画像は、JPEG・PNG・WebPで5MB以下だけ受け付ける
  def validate_image
    return unless image.attached?

    errors.add(:image, "はJPEG・PNG・WebPの形式にしてください") unless IMAGE_TYPES.include?(image.content_type)
    errors.add(:image, "は5MB以下にしてください") if image.byte_size > MAX_IMAGE_SIZE
  end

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
