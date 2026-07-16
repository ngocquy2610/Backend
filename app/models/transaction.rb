class Transaction < ApplicationRecord
  belongs_to :product
  belongs_to :store

  TYPES = %w[order return adjustment].freeze

  validates :type, inclusion: { in: TYPES }
  validates :quantity, presence: true, numericality: { other_than: 0 }
  validates :occurred_at, presence: true
end