class CreatePrefectures < ActiveRecord::Migration[8.1]
  def change
    create_table :prefectures do |t|
      # 都道府県名。空は保存できない
      t.string :name, null: false

      t.timestamps
    end

    # 同じ都道府県を2回登録できないようにする
    add_index :prefectures, :name, unique: true
  end
end
