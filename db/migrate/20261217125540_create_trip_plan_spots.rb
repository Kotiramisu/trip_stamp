class CreateTripPlanSpots < ActiveRecord::Migration[8.1]
  def change
    create_table :trip_plan_spots do |t|
      t.references :trip_plan, null: false, foreign_key: true
      t.references :spot, null: false, foreign_key: true
      t.integer :visit_order, null: false
      t.integer :day_number
      t.integer :stay_duration
      t.string :transport
      t.integer :cost

      t.timestamps
    end
  end
end
