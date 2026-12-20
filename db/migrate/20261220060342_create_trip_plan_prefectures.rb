class CreateTripPlanPrefectures < ActiveRecord::Migration[8.1]
  def change
    create_table :trip_plan_prefectures do |t|
      t.references :trip_plan, null: false, foreign_key: true
      t.references :prefecture, null: false, foreign_key: true

      t.timestamps
    end
    add_index :trip_plan_prefectures, [ :trip_plan_id, :prefecture_id ], unique: true
  end
end
