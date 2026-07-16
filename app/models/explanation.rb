class Explanation < ApplicationRecord
  belongs_to :explainable, polymorphic: true

  validates :explainable_type, presence: true
  validates :explainable_id, presence: true
  validates :reason_summary, presence: true
end