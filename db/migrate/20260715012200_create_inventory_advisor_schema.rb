class CreateInventoryAdvisorSchema < ActiveRecord::Migration[8.0]
  private

  def add_fk_if_compatible(from_table, to_table, **options)
    column = options[:column]&.to_s
    primary_key = (options[:primary_key] || :id).to_s

    return unless column
    return unless table_exists?(from_table) && table_exists?(to_table)
    return unless column_exists?(from_table, column) && column_exists?(to_table, primary_key)

    from_type = connection.columns(from_table).find { |c| c.name == column }&.sql_type
    to_type = connection.columns(to_table).find { |c| c.name == primary_key }&.sql_type
    return unless from_type == to_type

    add_foreign_key(from_table, to_table, **options.merge(if_not_exists: true))
  end

  public

  def up
    enable_extension "pgcrypto" unless extension_enabled?("pgcrypto")

    # ============================================================
    # 1. CATALOG / DIMENSION TABLES
    # ============================================================

    create_table :stores, id: :uuid, if_not_exists: true do |t|
      t.text :name, null: false
      t.text :region
      t.text :timezone, null: false, default: "UTC"
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    create_table :suppliers, id: :uuid, if_not_exists: true do |t|
      t.text :name, null: false
      t.text :contact_email
      t.text :contact_phone
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    create_table :products, id: :uuid, if_not_exists: true do |t|
      t.text :sku, null: false
      t.text :name, null: false
      t.text :category, null: false
      t.decimal :unit_cost, precision: 12, scale: 2
      t.decimal :unit_price, precision: 12, scale: 2
      t.uuid :default_supplier_id
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    add_index :products, :sku, unique: true, if_not_exists: true if column_exists?(:products, :sku)
    if column_exists?(:products, :default_supplier_id)
      add_fk_if_compatible :products, :suppliers, column: :default_supplier_id, if_not_exists: true
    end

    create_table :users, id: :uuid, if_not_exists: true do |t|
      t.text :name, null: false
      t.text :email, null: false
      t.text :role, null: false, default: "manager"
      t.uuid :store_id
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    add_index :users, :email, unique: true, if_not_exists: true if column_exists?(:users, :email)
    add_fk_if_compatible :users, :stores, column: :store_id, if_not_exists: true if column_exists?(:users, :store_id)

    create_table :product_store_stock, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id, null: false
      t.uuid :store_id, null: false
      t.integer :current_stock, null: false, default: 0
      t.timestamptz :updated_at, null: false, default: -> { "now()" }
    end

    add_index :product_store_stock, [:product_id, :store_id], unique: true, if_not_exists: true
    add_fk_if_compatible :product_store_stock, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :product_store_stock, :stores, column: :store_id, if_not_exists: true

    # ============================================================
    # 2. RAW TRANSACTIONAL DATA
    # ============================================================

    create_table :transactions, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id, null: false
      t.uuid :store_id, null: false
      t.text :type, null: false
      t.integer :quantity, null: false
      t.decimal :unit_price, precision: 12, scale: 2
      t.timestamptz :occurred_at, null: false
      t.text :source
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    add_check_constraint :transactions,
                         "type IN ('order','return','adjustment')",
                         name: "transactions_type_check",
                         if_not_exists: true

    add_index :transactions, [:product_id, :store_id, :occurred_at], name: "idx_transactions_product_store_date", if_not_exists: true
    add_fk_if_compatible :transactions, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :transactions, :stores, column: :store_id, if_not_exists: true

    create_table :purchase_orders, id: :uuid, if_not_exists: true do |t|
      t.uuid :supplier_id, null: false
      t.uuid :product_id, null: false
      t.uuid :store_id, null: false
      t.integer :quantity, null: false
      t.text :status, null: false, default: "placed"
      t.date :order_date, null: false
      t.date :promised_date
      t.date :actual_delivery_date
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    add_index :purchase_orders, :supplier_id, name: "idx_po_supplier", if_not_exists: true
    add_index :purchase_orders, [:product_id, :store_id], name: "idx_po_product_store", if_not_exists: true
    add_fk_if_compatible :purchase_orders, :suppliers, column: :supplier_id, if_not_exists: true
    add_fk_if_compatible :purchase_orders, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :purchase_orders, :stores, column: :store_id, if_not_exists: true

    create_table :promotions, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id
      t.text :category
      t.decimal :discount_pct, precision: 5, scale: 2
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.decimal :expected_uplift_pct, precision: 6, scale: 2
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    add_fk_if_compatible :promotions, :products, column: :product_id, if_not_exists: true

    create_table :calendar_events, id: :uuid, if_not_exists: true do |t|
      t.text :name, null: false
      t.date :event_date, null: false
      t.text :scope, null: false, default: "global"
      t.text :category
      t.decimal :expected_uplift_pct, precision: 6, scale: 2
    end

    # ============================================================
    # 3. FOUNDATION MODULE OUTPUTS
    # ============================================================

    create_table :consumption_profiles, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id, null: false
      t.uuid :store_id, null: false
      t.decimal :avg_daily_sales, precision: 10, scale: 2, null: false
      t.decimal :weekday_avg, precision: 10, scale: 2
      t.decimal :weekend_avg, precision: 10, scale: 2
      t.decimal :moving_avg_7d, precision: 10, scale: 2
      t.decimal :moving_avg_30d, precision: 10, scale: 2
      t.timestamptz :computed_at, null: false, default: -> { "now()" }
    end

    add_index :consumption_profiles, [:product_id, :store_id, :computed_at], name: "idx_consumption_product_store", if_not_exists: true
    add_fk_if_compatible :consumption_profiles, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :consumption_profiles, :stores, column: :store_id, if_not_exists: true

    create_table :supplier_reliability, id: :uuid, if_not_exists: true do |t|
      t.uuid :supplier_id, null: false
      t.decimal :avg_delay_days, precision: 6, scale: 2, null: false
      t.decimal :on_time_rate, precision: 5, scale: 2
      t.decimal :reliability_score, precision: 5, scale: 2
      t.timestamptz :computed_at, null: false, default: -> { "now()" }
    end

    add_index :supplier_reliability, [:supplier_id, :computed_at], name: "idx_supplier_reliability_supplier", if_not_exists: true
    add_fk_if_compatible :supplier_reliability, :suppliers, column: :supplier_id, if_not_exists: true

    # ============================================================
    # 4. ANALYSIS MODULE OUTPUTS
    # ============================================================

    create_table :forecasts, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id, null: false
      t.uuid :store_id, null: false
      t.uuid :consumption_profile_id
      t.date :projected_stockout_date
      t.date :confidence_low_date
      t.date :confidence_high_date
      t.decimal :trend_factor, precision: 6, scale: 3
      t.decimal :promotion_uplift_pct, precision: 6, scale: 2
      t.timestamptz :computed_at, null: false, default: -> { "now()" }
    end

    add_index :forecasts, [:product_id, :store_id, :computed_at], name: "idx_forecasts_product_store", if_not_exists: true
    add_fk_if_compatible :forecasts, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :forecasts, :stores, column: :store_id, if_not_exists: true
    add_fk_if_compatible :forecasts, :consumption_profiles, column: :consumption_profile_id, if_not_exists: true

    create_table :product_classifications, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id, null: false
      t.uuid :store_id, null: false
      t.text :tier, null: false
      t.timestamptz :computed_at, null: false, default: -> { "now()" }
    end

    add_check_constraint :product_classifications,
                         "tier IN ('fast','medium','slow','dead')",
                         name: "product_classifications_tier_check",
                         if_not_exists: true

    add_index :product_classifications, [:product_id, :store_id, :computed_at], name: "idx_classification_product_store", if_not_exists: true
    add_fk_if_compatible :product_classifications, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :product_classifications, :stores, column: :store_id, if_not_exists: true

    # ============================================================
    # 5. DECISION MODULE OUTPUTS
    # ============================================================

    create_table :reorder_recommendations, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id, null: false
      t.uuid :store_id, null: false
      t.uuid :supplier_id
      t.uuid :forecast_id
      t.integer :recommended_qty, null: false
      t.integer :safety_stock
      t.date :order_by_date, null: false
      t.text :status, null: false, default: "pending"
      t.timestamptz :computed_at, null: false, default: -> { "now()" }
    end

    add_index :reorder_recommendations, [:product_id, :store_id, :status], name: "idx_reorder_product_store", if_not_exists: true
    add_fk_if_compatible :reorder_recommendations, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :reorder_recommendations, :stores, column: :store_id, if_not_exists: true
    add_fk_if_compatible :reorder_recommendations, :suppliers, column: :supplier_id, if_not_exists: true
    add_fk_if_compatible :reorder_recommendations, :forecasts, column: :forecast_id, if_not_exists: true

    create_table :overstock_flags, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id, null: false
      t.uuid :store_id, null: false
      t.decimal :days_of_supply, precision: 10, scale: 1, null: false
      t.text :risk_level, null: false, default: "low"
      t.text :suggested_action
      t.timestamptz :computed_at, null: false, default: -> { "now()" }
    end

    add_index :overstock_flags, [:product_id, :store_id, :risk_level], name: "idx_overstock_product_store", if_not_exists: true
    add_fk_if_compatible :overstock_flags, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :overstock_flags, :stores, column: :store_id, if_not_exists: true

    create_table :transfer_recommendations, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id, null: false
      t.uuid :from_store_id, null: false
      t.uuid :to_store_id, null: false
      t.integer :quantity, null: false
      t.text :reason
      t.text :status, null: false, default: "pending"
      t.timestamptz :computed_at, null: false, default: -> { "now()" }
    end

    add_index :transfer_recommendations, [:product_id, :status], name: "idx_transfer_product", if_not_exists: true
    add_fk_if_compatible :transfer_recommendations, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :transfer_recommendations, :stores, column: :from_store_id, if_not_exists: true
    add_fk_if_compatible :transfer_recommendations, :stores, column: :to_store_id, if_not_exists: true

    # ============================================================
    # 6. STRATEGY ENGINE OUTPUT
    # ============================================================

    create_table :strategies, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id, null: false
      t.uuid :store_id, null: false
      t.uuid :reorder_recommendation_id
      t.uuid :transfer_recommendation_id
      t.jsonb :plan, null: false
      t.decimal :estimated_saving, precision: 14, scale: 2
      t.text :status, null: false, default: "pending"
      t.timestamptz :computed_at, null: false, default: -> { "now()" }
      t.uuid :approved_by
      t.timestamptz :approved_at
    end

    add_index :strategies, [:product_id, :store_id, :status], name: "idx_strategies_product_store", if_not_exists: true
    add_fk_if_compatible :strategies, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :strategies, :stores, column: :store_id, if_not_exists: true
    add_fk_if_compatible :strategies, :reorder_recommendations, column: :reorder_recommendation_id, if_not_exists: true
    add_fk_if_compatible :strategies, :transfer_recommendations, column: :transfer_recommendation_id, if_not_exists: true
    add_fk_if_compatible :strategies, :users, column: :approved_by, if_not_exists: true

    # ============================================================
    # 7. CROSS-CUTTING: EXPLANATIONS
    # ============================================================

    create_table :explanations, id: :uuid, if_not_exists: true do |t|
      t.text :explainable_type, null: false
      t.uuid :explainable_id, null: false
      t.text :reason_summary, null: false
      t.jsonb :contributing_factors
      t.timestamptz :computed_at, null: false, default: -> { "now()" }
    end

    add_index :explanations, [:explainable_type, :explainable_id], name: "idx_explanations_target", if_not_exists: true

    # ============================================================
    # 8. ON-DEMAND / API LAYER
    # ============================================================

    create_table :simulation_runs, id: :uuid, if_not_exists: true do |t|
      t.uuid :product_id
      t.uuid :store_id
      t.uuid :user_id
      t.jsonb :scenario_input, null: false
      t.jsonb :scenario_output, null: false
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    add_fk_if_compatible :simulation_runs, :products, column: :product_id, if_not_exists: true
    add_fk_if_compatible :simulation_runs, :stores, column: :store_id, if_not_exists: true
    add_fk_if_compatible :simulation_runs, :users, column: :user_id, if_not_exists: true

    create_table :chat_sessions, id: :uuid, if_not_exists: true do |t|
      t.uuid :user_id, null: false
      t.timestamptz :started_at, null: false, default: -> { "now()" }
    end

    add_fk_if_compatible :chat_sessions, :users, column: :user_id, if_not_exists: true

    create_table :chat_messages, id: :uuid, if_not_exists: true do |t|
      t.uuid :session_id, null: false
      t.text :role, null: false
      t.text :content, null: false
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    add_check_constraint :chat_messages,
                         "role IN ('user','assistant')",
                         name: "chat_messages_role_check",
                         if_not_exists: true

    add_index :chat_messages, [:session_id, :created_at], name: "idx_chat_messages_session", if_not_exists: true
    add_fk_if_compatible :chat_messages, :chat_sessions, column: :session_id, if_not_exists: true

    create_table :daily_reports, id: :uuid, if_not_exists: true do |t|
      t.uuid :store_id
      t.date :report_date, null: false
      t.jsonb :summary, null: false
      t.timestamptz :sent_at
      t.timestamptz :created_at, null: false, default: -> { "now()" }
    end

    add_index :daily_reports, [:store_id, :report_date], unique: true, if_not_exists: true
    add_fk_if_compatible :daily_reports, :stores, column: :store_id, if_not_exists: true
  end

  def down
    drop_table :daily_reports
    drop_table :chat_messages
    drop_table :chat_sessions
    drop_table :simulation_runs
    drop_table :explanations
    drop_table :strategies
    drop_table :transfer_recommendations
    drop_table :overstock_flags
    drop_table :reorder_recommendations
    drop_table :product_classifications
    drop_table :forecasts
    drop_table :supplier_reliability
    drop_table :consumption_profiles
    drop_table :calendar_events
    drop_table :promotions
    drop_table :purchase_orders
    drop_table :transactions
    drop_table :product_store_stock
    drop_table :users
    drop_table :products
    drop_table :suppliers
    drop_table :stores
  end
end