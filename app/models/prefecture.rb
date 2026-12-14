class Prefecture < ApplicationRecord
  # 都道府県名は入力必須で、同じ名前は登録できない
  validates :name, presence: true, uniqueness: true
end
