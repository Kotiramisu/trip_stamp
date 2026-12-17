class CreateSpots < ActiveRecord::Migration[8.1]
  def change
    create_table :spots do |t|
      t.string :name, null: false

      t.timestamps
    end
    add_index :spots, :name, unique: true
  end
end
