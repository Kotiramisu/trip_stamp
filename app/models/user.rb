class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # ユーザーは複数のプランを持つ。ユーザーを削除したら、そのプランも削除する
  has_many :trip_plans, dependent: :destroy

  # ユーザー名は入力必須で、20文字まで
  validates :username, presence: true, length: { maximum: 20 }
end
