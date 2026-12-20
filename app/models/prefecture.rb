class Prefecture < ApplicationRecord
  # 地方ごとの都道府県（選択画面や、後で作る検索で使う）
  REGIONS = {
    "北海道・東北" => %w[北海道 青森県 岩手県 宮城県 秋田県 山形県 福島県],
    "関東" => %w[茨城県 栃木県 群馬県 埼玉県 千葉県 東京都 神奈川県],
    "中部" => %w[新潟県 富山県 石川県 福井県 山梨県 長野県 岐阜県 静岡県 愛知県],
    "近畿" => %w[三重県 滋賀県 京都府 大阪府 兵庫県 奈良県 和歌山県],
    "中国・四国" => %w[鳥取県 島根県 岡山県 広島県 山口県 徳島県 香川県 愛媛県 高知県],
    "九州・沖縄" => %w[福岡県 佐賀県 長崎県 熊本県 大分県 宮崎県 鹿児島県 沖縄県]
  }.freeze

  has_many :trip_plan_prefectures, dependent: :restrict_with_error
  has_many :trip_plans, through: :trip_plan_prefectures

  # 都道府県名は入力必須で、同じ名前は登録できない
  validates :name, presence: true, uniqueness: true
end
