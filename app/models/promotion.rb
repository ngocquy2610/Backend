class Promotion < ApplicationRecord
  belongs_to :product, optional: true

  validates :start_date, presence: true
  validates :end_date, presence: true
end