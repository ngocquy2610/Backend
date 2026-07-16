class ReorderRecommendation < ApplicationRecord
  belongs_to :product
  belongs_to :store
  belongs_to :supplier, optional: true
  belongs_to :forecast, optional: true

  has_many :strategies, dependent: :nullify
  has_many :explanations, as: :explainable, dependent: :nullify

  STATUSES = %w[pending approved rejected ordered].freeze

  validates :recommended_qty, presence: true, numericality: { greater_than: 0 }
  validates :order_by_date, presence: true
  validates :status, inclusion: { in: STATUSES }
end