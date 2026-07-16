class SimulationRun < ApplicationRecord
  belongs_to :product, optional: true
  belongs_to :store, optional: true
  belongs_to :user, optional: true

  validates :scenario_input, presence: true
  validates :scenario_output, presence: true
end