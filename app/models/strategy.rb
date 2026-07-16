class Strategy < ApplicationRecord
  belongs_to :product
  belongs_to :store
  belongs_to :reorder_recommendation, optional: true
  belongs_to :transfer_recommendation, optional: true
  belongs_to :approved_by_user, class_name: "User", foreign_key: :approved_by, optional: true

  has_many :explanations, as: :explainable, dependent: :nullify

  STATUSES = %w[pending approved executed dismissed].freeze

  validates :plan, presence: true
  validates :status, inclusion: { in: STATUSES }
end