class DailyReport < ApplicationRecord
  belongs_to :store, optional: true

  validates :report_date, presence: true
  validates :summary, presence: true
  validates :store_id, uniqueness: { scope: :report_date }, allow_nil: true
end