class User < ApplicationRecord
  belongs_to :store, optional: true

  has_many :simulation_runs, dependent: :nullify
  has_many :chat_sessions, dependent: :restrict_with_error
  has_many :approved_strategies, class_name: "Strategy", foreign_key: :approved_by, dependent: :nullify

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :role, presence: true
end