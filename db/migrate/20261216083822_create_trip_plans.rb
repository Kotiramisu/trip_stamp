class CreateTripPlans < ActiveRecord::Migration[8.1]
  def change
    create_table :trip_plans do |t|
      t.string :title, null: false
      t.integer :budget, null: false
      t.integer :days, null: false
      t.integer :visited_year, null: false
      t.integer :visited_month, null: false
      t.text :body
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
