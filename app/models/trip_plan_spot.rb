class TripPlanSpot < ApplicationRecord
  belongs_to :trip_plan
  # スポットは保存の直前に名前から決めるので、入力チェックの時点では空でもよい
  belongs_to :spot, optional: true

  # フォームで入力するスポット名（DBの列ではない）
  attribute :spot_name, :string

  before_save :assign_spot

  validates :spot_name, presence: true, length: { maximum: 100 }
  validates :visit_order, presence: true,
                          numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validates :day_number, :stay_duration,
            numericality: { only_integer: true, greater_than_or_equal_to: 1 }, allow_nil: true
  validates :cost, :transport_cost, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :transport, length: { maximum: 50 }

  # 入力がなければ、登録済みのスポット名を返す（編集画面の初期表示用）
  def spot_name
    super.nil? ? spot&.name : super
  end

  private

  # 同じ名前のスポットがあれば使い回し、なければ作る
  def assign_spot
    self.spot = Spot.find_or_create_by!(name: spot_name.strip)
  end
end
