class Store < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :product_store_stock, dependent: :restrict_with_error
  has_many :transactions, dependent: :restrict_with_error
  has_many :purchase_orders, dependent: :restrict_with_error
  has_many :consumption_profiles, dependent: :restrict_with_error
  has_many :forecasts, dependent: :restrict_with_error
  has_many :product_classifications, dependent: :restrict_with_error
  has_many :reorder_recommendations, dependent: :restrict_with_error
  has_many :overstock_flags, dependent: :restrict_with_error
  has_many :transfer_recommendations_as_from, class_name: "TransferRecommendation", foreign_key: :from_store_id, dependent: :restrict_with_error
  has_many :transfer_recommendations_as_to, class_name: "TransferRecommendation", foreign_key: :to_store_id, dependent: :restrict_with_error
  has_many :strategies, dependent: :restrict_with_error
  has_many :simulation_runs, dependent: :nullify
  has_many :daily_reports, dependent: :nullify

  validates :name, presence: true
  validates :timezone, presence: true
end