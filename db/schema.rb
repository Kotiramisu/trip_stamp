# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_20_152221) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "prefectures", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_prefectures_on_name", unique: true
  end

  create_table "spots", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_spots_on_name", unique: true
  end

  create_table "tags", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "trip_plan_prefectures", force: :cascade do |t|
    t.bigint "trip_plan_id", null: false
    t.bigint "prefecture_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["prefecture_id"], name: "index_trip_plan_prefectures_on_prefecture_id"
    t.index ["trip_plan_id", "prefecture_id"], name: "index_trip_plan_prefectures_on_trip_plan_id_and_prefecture_id", unique: true
    t.index ["trip_plan_id"], name: "index_trip_plan_prefectures_on_trip_plan_id"
  end

  create_table "trip_plan_spots", force: :cascade do |t|
    t.bigint "trip_plan_id", null: false
    t.bigint "spot_id", null: false
    t.integer "visit_order", null: false
    t.integer "day_number"
    t.integer "stay_duration"
    t.string "transport"
    t.integer "cost"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "transport_cost"
    t.index ["spot_id"], name: "index_trip_plan_spots_on_spot_id"
    t.index ["trip_plan_id"], name: "index_trip_plan_spots_on_trip_plan_id"
  end

  create_table "trip_plan_tags", force: :cascade do |t|
    t.bigint "trip_plan_id", null: false
    t.bigint "tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tag_id"], name: "index_trip_plan_tags_on_tag_id"
    t.index ["trip_plan_id", "tag_id"], name: "index_trip_plan_tags_on_trip_plan_id_and_tag_id", unique: true
    t.index ["trip_plan_id"], name: "index_trip_plan_tags_on_trip_plan_id"
  end

  create_table "trip_plans", force: :cascade do |t|
    t.string "title", null: false
    t.integer "budget", null: false
    t.integer "days", null: false
    t.integer "visited_year", null: false
    t.integer "visited_month", null: false
    t.text "body"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_trip_plans_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "username", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "trip_plan_prefectures", "prefectures"
  add_foreign_key "trip_plan_prefectures", "trip_plans"
  add_foreign_key "trip_plan_spots", "spots"
  add_foreign_key "trip_plan_spots", "trip_plans"
  add_foreign_key "trip_plan_tags", "tags"
  add_foreign_key "trip_plan_tags", "trip_plans"
  add_foreign_key "trip_plans", "users"
end
