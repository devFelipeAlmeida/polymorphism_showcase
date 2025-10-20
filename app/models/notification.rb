class Notification < ApplicationRecord
  belongs_to :notifiable, polymorphic: true
  belongs_to :user

  validates :title, presence: true
  validates :content, presence: true
  validates :notification_type, inclusion: { in: %w[info warning error success] }

  scope :unread, -> { where(read_at: nil) }
  scope :read, -> { where.not(read_at: nil) }
  scope :by_type, ->(type) { where(notification_type: type) }
  scope :recent, -> { order(created_at: :desc) }
  scope :count_by_type, -> { group(:notification_type).count }
  scope :count_by_notifiable_type, -> { group(:notifiable_type).count }

  def read?
    @read_status ||= read_at.present?
  end

  def unread?
    @unread_status ||= !read?
  end

  def mark_as_read!
    return if read?
    update!(read_at: Time.current)
    @read_status = nil
    @unread_status = nil
  end

  def mark_as_unread!
    return unless read?
    update!(read_at: nil)
    @read_status = nil
    @unread_status = nil
  end

  def subject_description
    @subject_description ||=
      notifiable.respond_to?(:notification_subject) ? notifiable.notification_subject : notifiable.to_s
  end

  def contextual_data
    @contextual_data ||=
      case notifiable_type
      when "Order"
        {
          order_number: notifiable.order_number,
          status: notifiable.status,
          total: notifiable.total_amount
        }
      when "Message"
        {
          sender: notifiable.sender.name,
          recipient: notifiable.recipient.name,
          message_type: notifiable.message_type
        }
      when "SystemAlert"
        {
          severity: notifiable.severity,
          category: notifiable.category,
          auto_resolve: notifiable.auto_resolve
        }
      else
        {}
      end
  end
end
