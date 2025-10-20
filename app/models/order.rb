class Order < ApplicationRecord
  belongs_to :user

  has_many :notifications, as: :notifiable, dependent: :destroy

  validates :order_number, presence: true, uniqueness: true
  validates :status, inclusion: { in: %w[pending processing shipped delivered cancelled] }
  validates :total_amount, presence: true, numericality: { greater_than: 0 }

  scope :pending, -> { where(status: "pending") }
  scope :completed, -> { where(status: "delivered") }
  scope :cancelled, -> { where(status: "cancelled") }

  after_update :create_status_notification, if: :saved_change_to_status?

  def notification_subject
    @notification_subject ||= "Order ##{order_number} - #{status.humanize}"
  end

  def status_color
    @status_color ||=
      case status
      when "pending" then "yellow"
      when "processing" then "blue"
      when "shipped" then "purple"
      when "delivered" then "green"
      when "cancelled" then "red"
      end
  end

  def can_be_cancelled?
    @can_be_cancelled ||= %w[pending processing].include?(status)
  end

  private

  def create_status_notification
    notifications.create!(
      user: user,
      title: status_notification_title,
      content: status_notification_content,
      notification_type: status_notification_type
    )
  end

  def status_notification_title
    @status_notification_title ||= "Order Status Updated"
  end

  def status_notification_content
    @status_notification_content ||= "Your order ##{order_number} is now #{status.humanize.downcase}"
  end

  def status_notification_type
    @status_notification_type ||=
      case status
      when "delivered" then "success"
      when "cancelled" then "warning"
      when "shipped" then "info"
      else "info"
      end
  end
end
