class ChatSession < ApplicationRecord
  belongs_to :user

  has_many :chat_messages, dependent: :restrict_with_error
end