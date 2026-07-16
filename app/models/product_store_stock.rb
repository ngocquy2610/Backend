class ProductStoreStock < ApplicationRecord
  belongs_to :product
  belongs_to :store

  validates :current_stock, numericality: { greater_than_or_equal_to: 0 }
  validates :product_id, uniqueness: { scope: :store_id }
end