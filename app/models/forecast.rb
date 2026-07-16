class Forecast < ApplicationRecord
  belongs_to :product
  belongs_to :store
  belongs_to :consumption_profile, optional: true

  has_many :reorder_recommendations, dependent: :nullify
  has_many :explanations, as: :explainable, dependent: :nullify

  validates :projected_stockout_date, presence: true
end