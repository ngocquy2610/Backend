class SupplierReliability < ApplicationRecord
  belongs_to :supplier

  validates :avg_delay_days, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :on_time_rate, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true
  validates :reliability_score, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true
end