class OverstockFlag < ApplicationRecord
  belongs_to :product
  belongs_to :store

  has_many :explanations, as: :explainable, dependent: :nullify

  RISK_LEVELS = %w[low medium high].freeze

  validates :days_of_supply, presence: true, numericality: { greater_than: 0 }
  validates :risk_level, inclusion: { in: RISK_LEVELS }
end