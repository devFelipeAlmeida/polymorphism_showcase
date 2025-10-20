class SystemAlert < ApplicationRecord
  has_many :notifications, as: :notifiable, dependent: :destroy

  validates :title, presence: true
  validates :description, presence: true
  validates :severity, inclusion: { in: %w[low medium high critical] }
  validates :category, inclusion: { in: %w[security performance maintenance update system] }

  scope :active, -> { where(resolved_at: nil) }
  scope :resolved, -> { where.not(resolved_at: nil) }
  scope :by_severity, ->(severity) { where(severity: severity) }
  scope :critical, -> { where(severity: "critical") }

  after_create :create_system_alert_notifications
  after_update :auto_resolve_if_configured, if: :saved_change_to_resolved_at?

  def notification_subject
    @notification_subject ||= "System Alert: #{title} (#{severity.upcase})"
  end

  def resolved?
    @resolved_status ||= resolved_at.present?
  end

  def resolve!
    return if resolved?
    update!(resolved_at: Time.current)
    @resolved_status = nil
  end

  def critical?
    @is_critical ||= severity == "critical"
  end

  def affects_all_users?
    @affects_all_users ||= %w[security system].include?(category)
  end

  def severity_color
    @severity_color ||=
      case severity
      when "low" then "green"
      when "medium" then "yellow"
      when "high" then "orange"
      when "critical" then "red"
      end
  end

  def days_active
    return 0 if resolved?
    @days_active ||= (Time.current - created_at) / 1.day
  end

  private

  def create_system_alert_notifications
    users_to_notify.find_each do |user|
      notifications.create!(
        user: user,
        title: alert_notification_title,
        content: alert_notification_content,
        notification_type: alert_notification_type
      )
    end
  end

  def users_to_notify
    @users_to_notify ||=
      if critical? || affects_all_users?
        User.active
      else
        User.admins
      end
  end

  def alert_notification_title
    @alert_notification_title ||= "System Alert - #{severity.upcase}"
  end

  def alert_notification_content
    @alert_notification_content ||= "#{category.humanize}: #{title}"
  end

  def alert_notification_type
    @alert_notification_type ||=
      case severity
      when "critical" then "error"
      when "high" then "warning"
      when "medium" then "warning"
      else "info"
      end
  end

  def auto_resolve_if_configured
    if auto_resolve && resolved?
      notifications.update_all(
        title: "#{notifications.first&.title} - RESOLVED",
        updated_at: Time.current
      )
    end
  end
end
