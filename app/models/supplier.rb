class Supplier < ApplicationRecord
  has_many :products, dependent: :nullify
  has_many :purchase_orders, dependent: :restrict_with_error
  has_many :supplier_reliability, dependent: :restrict_with_error
  has_many :reorder_recommendations, dependent: :nullify

  validates :name, presence: true
end