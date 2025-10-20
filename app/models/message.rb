class Message < ApplicationRecord
  belongs_to :sender, class_name: "User"
  belongs_to :recipient, class_name: "User"

  has_many :notifications, as: :notifiable, dependent: :destroy

  validates :subject, presence: true
  validates :body, presence: true
  validates :message_type, inclusion: { in: %w[personal system announcement urgent] }

  scope :unread, -> { where(read_at: nil) }
  scope :urgent, -> { where(message_type: "urgent") }
  scope :system_messages, -> { where(message_type: "system") }
  scope :between_users, ->(user1, user2) {
    where(
      "(sender_id = ? AND recipient_id = ?) OR (sender_id = ? AND recipient_id = ?)",
      user1.id, user2.id, user2.id, user1.id
    )
  }

  after_create :create_message_notification

  def notification_subject
    @notification_subject ||= "Mensagem: #{subject}"
  end

  def read?
    @read_status ||= read_at.present?
  end

  def mark_as_read!
    return if read?
    update!(read_at: Time.current)
    @read_status = nil
  end

  def urgent?
    @is_urgent ||= message_type == "urgent"
  end

  def system_message?
    @is_system_message ||= message_type == "system"
  end

  def conversation_partner(current_user)
    @conversation_partner ||= {}
    @conversation_partner[current_user.id] ||= (current_user == sender ? recipient : sender)
  end

  private

  def create_message_notification
    notifications.create!(
      user: recipient,
      title: notification_title,
      content: notification_content,
      notification_type: notification_type_for_message
    )
  end

  def notification_title
    @notification_title ||= "Nova Mensagem#{' URGENTE' if urgent?}"
  end

  def notification_content
    @notification_content ||= "#{sender.name} enviou: #{subject}"
  end

  def notification_type_for_message
    @notification_type_for_message ||=
      case message_type
      when "urgent" then "warning"
      when "system" then "info"
      when "announcement" then "success"
      else "info"
      end
  end
end
