class ConsumptionProfile < ApplicationRecord
  belongs_to :product
  belongs_to :store

  has_many :forecasts, dependent: :nullify

  validates :avg_daily_sales, presence: true, numericality: { greater_than_or_equal_to: 0 }
end