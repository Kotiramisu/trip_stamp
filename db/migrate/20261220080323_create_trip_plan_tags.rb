class CreateTripPlanTags < ActiveRecord::Migration[8.1]
  def change
    create_table :trip_plan_tags do |t|
      t.references :trip_plan, null: false, foreign_key: true
      t.references :tag, null: false, foreign_key: true

      t.timestamps
    end
    add_index :trip_plan_tags, [ :trip_plan_id, :tag_id ], unique: true
  end
end
