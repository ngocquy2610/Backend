class ProductClassification < ApplicationRecord
  belongs_to :product
  belongs_to :store

  TIERS = %w[fast medium slow dead].freeze

  validates :tier, inclusion: { in: TIERS }
end