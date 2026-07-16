class TransferRecommendation < ApplicationRecord
  belongs_to :product
  belongs_to :from_store, class_name: "Store"
  belongs_to :to_store, class_name: "Store"

  has_many :strategies, dependent: :nullify

  STATUSES = %w[pending approved in_transit completed].freeze

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: STATUSES }
end