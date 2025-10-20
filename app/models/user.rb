class User < ApplicationRecord
  has_many :notifications, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :sent_messages, class_name: "Message", foreign_key: "sender_id", dependent: :destroy
  has_many :received_messages, class_name: "Message", foreign_key: "recipient_id", dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, inclusion: { in: %w[admin user manager] }

  scope :admins, -> { where(role: "admin") }
  scope :active, -> { where(active: true) }

  def full_name
    @full_name ||= "#{name} (#{email})"
  end

  def admin?
    @is_admin ||= role == "admin"
  end
end
