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

ActiveRecord::Schema[8.1].define(version: 2026_07_15_012200) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "calendar_events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "category"
    t.date "event_date", null: false
    t.decimal "expected_uplift_pct", precision: 6, scale: 2
    t.text "name", null: false
    t.text "scope", default: "global", null: false
  end

  create_table "chat_messages", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "content", null: false
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.text "role", null: false
    t.uuid "session_id", null: false
    t.index ["session_id", "created_at"], name: "idx_chat_messages_session"
    t.check_constraint "role = ANY (ARRAY['user'::text, 'assistant'::text])", name: "chat_messages_role_check"
  end

  create_table "chat_sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "started_at", default: -> { "now()" }, null: false
    t.uuid "user_id", null: false
  end

  create_table "consumption_profiles", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.decimal "avg_daily_sales", precision: 10, scale: 2, null: false
    t.timestamptz "computed_at", default: -> { "now()" }, null: false
    t.decimal "moving_avg_30d", precision: 10, scale: 2
    t.decimal "moving_avg_7d", precision: 10, scale: 2
    t.uuid "product_id", null: false
    t.uuid "store_id", null: false
    t.decimal "weekday_avg", precision: 10, scale: 2
    t.decimal "weekend_avg", precision: 10, scale: 2
    t.index ["product_id", "store_id", "computed_at"], name: "idx_consumption_product_store"
  end

  create_table "daily_reports", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.date "report_date", null: false
    t.timestamptz "sent_at"
    t.uuid "store_id"
    t.jsonb "summary", null: false
    t.index ["store_id", "report_date"], name: "index_daily_reports_on_store_id_and_report_date", unique: true
  end

  create_table "explanations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "computed_at", default: -> { "now()" }, null: false
    t.jsonb "contributing_factors"
    t.uuid "explainable_id", null: false
    t.text "explainable_type", null: false
    t.text "reason_summary", null: false
    t.index ["explainable_type", "explainable_id"], name: "idx_explanations_target"
  end

  create_table "forecasts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "computed_at", default: -> { "now()" }, null: false
    t.date "confidence_high_date"
    t.date "confidence_low_date"
    t.uuid "consumption_profile_id"
    t.uuid "product_id", null: false
    t.date "projected_stockout_date"
    t.decimal "promotion_uplift_pct", precision: 6, scale: 2
    t.uuid "store_id", null: false
    t.decimal "trend_factor", precision: 6, scale: 3
    t.index ["product_id", "store_id", "computed_at"], name: "idx_forecasts_product_store"
  end

  create_table "overstock_flags", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "computed_at", default: -> { "now()" }, null: false
    t.decimal "days_of_supply", precision: 10, scale: 1, null: false
    t.uuid "product_id", null: false
    t.text "risk_level", default: "low", null: false
    t.uuid "store_id", null: false
    t.text "suggested_action"
    t.index ["product_id", "store_id", "risk_level"], name: "idx_overstock_product_store"
  end

  create_table "product_classifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "computed_at", default: -> { "now()" }, null: false
    t.uuid "product_id", null: false
    t.uuid "store_id", null: false
    t.text "tier", null: false
    t.index ["product_id", "store_id", "computed_at"], name: "idx_classification_product_store"
    t.check_constraint "tier = ANY (ARRAY['fast'::text, 'medium'::text, 'slow'::text, 'dead'::text])", name: "product_classifications_tier_check"
  end

  create_table "product_store_stock", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "current_stock", default: 0, null: false
    t.uuid "product_id", null: false
    t.uuid "store_id", null: false
    t.timestamptz "updated_at", default: -> { "now()" }, null: false
    t.index ["product_id", "store_id"], name: "index_product_store_stock_on_product_id_and_store_id", unique: true
  end

  create_table "products", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.decimal "price", precision: 10, scale: 2
    t.datetime "updated_at", null: false
  end

  create_table "promotions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "category"
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.decimal "discount_pct", precision: 5, scale: 2
    t.date "end_date", null: false
    t.decimal "expected_uplift_pct", precision: 6, scale: 2
    t.uuid "product_id"
    t.date "start_date", null: false
  end

  create_table "purchase_orders", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.date "actual_delivery_date"
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.date "order_date", null: false
    t.uuid "product_id", null: false
    t.date "promised_date"
    t.integer "quantity", null: false
    t.text "status", default: "placed", null: false
    t.uuid "store_id", null: false
    t.uuid "supplier_id", null: false
    t.index ["product_id", "store_id"], name: "idx_po_product_store"
    t.index ["supplier_id"], name: "idx_po_supplier"
  end

  create_table "reorder_recommendations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "computed_at", default: -> { "now()" }, null: false
    t.uuid "forecast_id"
    t.date "order_by_date", null: false
    t.uuid "product_id", null: false
    t.integer "recommended_qty", null: false
    t.integer "safety_stock"
    t.text "status", default: "pending", null: false
    t.uuid "store_id", null: false
    t.uuid "supplier_id"
    t.index ["product_id", "store_id", "status"], name: "idx_reorder_product_store"
  end

  create_table "simulation_runs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.uuid "product_id"
    t.jsonb "scenario_input", null: false
    t.jsonb "scenario_output", null: false
    t.uuid "store_id"
    t.uuid "user_id"
  end

  create_table "stores", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.text "name", null: false
    t.text "region"
    t.text "timezone", default: "UTC", null: false
  end

  create_table "strategies", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "approved_at"
    t.uuid "approved_by"
    t.timestamptz "computed_at", default: -> { "now()" }, null: false
    t.decimal "estimated_saving", precision: 14, scale: 2
    t.jsonb "plan", null: false
    t.uuid "product_id", null: false
    t.uuid "reorder_recommendation_id"
    t.text "status", default: "pending", null: false
    t.uuid "store_id", null: false
    t.uuid "transfer_recommendation_id"
    t.index ["product_id", "store_id", "status"], name: "idx_strategies_product_store"
  end

  create_table "supplier_reliability", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.decimal "avg_delay_days", precision: 6, scale: 2, null: false
    t.timestamptz "computed_at", default: -> { "now()" }, null: false
    t.decimal "on_time_rate", precision: 5, scale: 2
    t.decimal "reliability_score", precision: 5, scale: 2
    t.uuid "supplier_id", null: false
    t.index ["supplier_id", "computed_at"], name: "idx_supplier_reliability_supplier"
  end

  create_table "suppliers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "contact_email"
    t.text "contact_phone"
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.text "name", null: false
  end

  create_table "transactions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.timestamptz "occurred_at", null: false
    t.uuid "product_id", null: false
    t.integer "quantity", null: false
    t.text "source"
    t.uuid "store_id", null: false
    t.text "type", null: false
    t.decimal "unit_price", precision: 12, scale: 2
    t.index ["product_id", "store_id", "occurred_at"], name: "idx_transactions_product_store_date"
    t.check_constraint "type = ANY (ARRAY['order'::text, 'return'::text, 'adjustment'::text])", name: "transactions_type_check"
  end

  create_table "transfer_recommendations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.timestamptz "computed_at", default: -> { "now()" }, null: false
    t.uuid "from_store_id", null: false
    t.uuid "product_id", null: false
    t.integer "quantity", null: false
    t.text "reason"
    t.text "status", default: "pending", null: false
    t.uuid "to_store_id", null: false
    t.index ["product_id", "status"], name: "idx_transfer_product"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "chat_messages", "chat_sessions", column: "session_id"
  add_foreign_key "consumption_profiles", "stores"
  add_foreign_key "daily_reports", "stores"
  add_foreign_key "forecasts", "consumption_profiles"
  add_foreign_key "forecasts", "stores"
  add_foreign_key "overstock_flags", "stores"
  add_foreign_key "product_classifications", "stores"
  add_foreign_key "product_store_stock", "stores"
  add_foreign_key "purchase_orders", "stores"
  add_foreign_key "purchase_orders", "suppliers"
  add_foreign_key "reorder_recommendations", "forecasts"
  add_foreign_key "reorder_recommendations", "stores"
  add_foreign_key "reorder_recommendations", "suppliers"
  add_foreign_key "simulation_runs", "stores"
  add_foreign_key "strategies", "reorder_recommendations"
  add_foreign_key "strategies", "stores"
  add_foreign_key "strategies", "transfer_recommendations"
  add_foreign_key "supplier_reliability", "suppliers"
  add_foreign_key "transactions", "stores"
  add_foreign_key "transfer_recommendations", "stores", column: "from_store_id"
  add_foreign_key "transfer_recommendations", "stores", column: "to_store_id"
end
