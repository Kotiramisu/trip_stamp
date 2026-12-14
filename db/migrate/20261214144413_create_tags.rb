class CreateTags < ActiveRecord::Migration[8.1]
  def change
    create_table :tags do |t|
      # タグ名。空は保存できない
      t.string :name, null: false

      t.timestamps
    end

    # 同じタグ名を2つ登録できないようにする
    add_index :tags, :name, unique: true
  end
end
