class CalendarEvent < ApplicationRecord
  validates :name, presence: true
  validates :event_date, presence: true
  validates :scope, presence: true
end