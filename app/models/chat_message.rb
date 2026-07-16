class ChatMessage < ApplicationRecord
  belongs_to :chat_session

  ROLES = %w[user assistant].freeze

  validates :role, inclusion: { in: ROLES }
  validates :content, presence: true
end