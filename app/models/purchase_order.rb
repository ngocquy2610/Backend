class PurchaseOrder < ApplicationRecord
  belongs_to :supplier
  belongs_to :product
  belongs_to :store

  STATUSES = %w[placed in_transit delivered cancelled].freeze

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: STATUSES }
  validates :order_date, presence: true
end