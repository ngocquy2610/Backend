class Product < ApplicationRecord
  belongs_to :default_supplier, class_name: "Supplier", optional: true

  has_many :product_store_stock, dependent: :restrict_with_error
  has_many :transactions, dependent: :restrict_with_error
  has_many :purchase_orders, dependent: :restrict_with_error
  has_many :promotions, dependent: :nullify
  has_many :consumption_profiles, dependent: :restrict_with_error
  has_many :forecasts, dependent: :restrict_with_error
  has_many :product_classifications, dependent: :restrict_with_error
  has_many :reorder_recommendations, dependent: :restrict_with_error
  has_many :overstock_flags, dependent: :restrict_with_error
  has_many :transfer_recommendations, dependent: :restrict_with_error
  has_many :strategies, dependent: :restrict_with_error
  has_many :simulation_runs, dependent: :nullify

  validates :sku, presence: true, uniqueness: true
  validates :name, presence: true
  validates :category, presence: true
end