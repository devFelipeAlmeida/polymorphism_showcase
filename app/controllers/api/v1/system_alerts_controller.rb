class Api::V1::SystemAlertsController < ApplicationController
  before_action :set_system_alert, only: [ :show, :update, :destroy, :resolve ]

  def index
    @alerts = SystemAlert.includes(:notifications)

    @alerts = @alerts.where(severity: params[:severity]) if params[:severity].present?
    @alerts = @alerts.where(category: params[:category]) if params[:category].present?
    @alerts = filter_by_status(@alerts, params[:status]) if params[:status].present?

    render json: {
      system_alerts: @alerts.order(created_at: :desc).map { |alert| alert_with_notifications(alert) },
      meta: {
        total_count: @alerts.count,
        active_count: SystemAlert.active.count,
        critical_count: SystemAlert.critical.count,
        severity_summary: SystemAlert.group(:severity).count,
        category_summary: SystemAlert.group(:category).count
      }
    }
  end

  def show
    render json: {
      system_alert: alert_with_full_details(@system_alert),
      affected_users: affected_users_summary(@system_alert),
      notifications: @system_alert.notifications.includes(:user).map { |notification|
        {
          id: notification.id,
          title: notification.title,
          content: notification.content,
          notification_type: notification.notification_type,
          user: {
            id: notification.user.id,
            name: notification.user.name,
            role: notification.user.role
          },
          read: notification.read?,
          created_at: notification.created_at
        }
      }
    }
  end

  def create
    @system_alert = SystemAlert.new(system_alert_params)

    if @system_alert.save
      notifications_created = @system_alert.notifications.count

      render json: {
        system_alert: alert_with_notifications(@system_alert),
        message: "System alert created successfully",
        automatic_notifications: {
          count: notifications_created,
          explanation: "Polymorphic notifications were automatically created based on severity and category"
        }
      }, status: :created
    else
      render json: {
        errors: @system_alert.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def update
    if @system_alert.update(system_alert_params)
      render json: {
        system_alert: alert_with_notifications(@system_alert),
        message: "System alert updated successfully"
      }
    else
      render json: {
        errors: @system_alert.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def destroy
    if @system_alert.destroy
      render json: { message: "System alert successfully removed" }
    else
      render json: {
        errors: [ "Unable to remove alert" ]
      }, status: :unprocessable_entity
    end
  end

  def resolve
    @system_alert.resolve!

    render json: {
      system_alert: alert_with_notifications(@system_alert),
      message: "Alert successfully resolved",
      days_active: @system_alert.days_active.round(1)
    }
  end

  def critical
    @critical_alerts = SystemAlert.critical.active.includes(:notifications)

    render json: {
      critical_alerts: @critical_alerts.map { |alert| alert_with_notifications(alert) },
      total_notifications_sent: @critical_alerts.joins(:notifications).count,
      affected_users_count: @critical_alerts.joins(:notifications).distinct.count("notifications.user_id")
    }
  end

  def polymorphic_demo
    alerts_with_notifications = SystemAlert.includes(:notifications)
                                          .joins(:notifications)
                                          .distinct
                                          .limit(5)

    demo_data = alerts_with_notifications.map do |alert|
      {
        system_alert: {
          id: alert.id,
          title: alert.title,
          severity: alert.severity,
          category: alert.category,
          notification_subject: alert.notification_subject
        },
        polymorphic_notifications: alert.notifications.includes(:user).map do |notification|
          {
            id: notification.id,
            title: notification.title,
            notifiable_type: notification.notifiable_type,
            notifiable_id: notification.notifiable_id,
            user_role: notification.user.role,
            contextual_data: notification.contextual_data
          }
        end
      }
    end

    render json: {
      demo_explanation: {
        concept: "Polymorphism with SystemAlerts",
        description: "Shows how system alerts use polymorphism to notify users based on business rules",
        automatic_notification_rules: {
          'critical': "Notifies all active users",
          'affects_all_users': "Notifies all for security and system categories",
          'default': "Notifica apenas administradores"
        },
        polymorphic_benefits: [
          "Single notifications table for all types",
          "Type-specific business rules in callbacks",
          "Common interface with specific implementations",
          "Dados contextuais ricos baseados no tipo"
        ]
      },
      data: demo_data
    }
  end

  private

  def set_system_alert
    @system_alert = SystemAlert.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "System alert not found" }, status: :not_found
  end

  def system_alert_params
    params.require(:system_alert).permit(:title, :description, :severity, :category, :auto_resolve)
  end

  def filter_by_status(alerts, status)
    case status
    when "active"
      alerts.active
    when "resolved"
      alerts.resolved
    else
      alerts
    end
  end

  def alert_with_notifications(alert)
    {
      id: alert.id,
      title: alert.title,
      description: alert.description,
      severity: alert.severity,
      severity_color: alert.severity_color,
      category: alert.category,
      auto_resolve: alert.auto_resolve,
      resolved: alert.resolved?,
      resolved_at: alert.resolved_at,
      critical: alert.critical?,
      affects_all_users: alert.affects_all_users?,
      days_active: alert.days_active.round(1),
      created_at: alert.created_at,
      updated_at: alert.updated_at,
      notifications_count: alert.notifications.count,
      affected_users_count: alert.notifications.distinct.count(:user_id)
    }
  end

  def alert_with_full_details(alert)
    alert_with_notifications(alert).merge({
      notification_subject: alert.notification_subject,
      polymorphic_interface_demo: {
        explanation: "Polymorphic interface implemented by SystemAlert",
        method_name: "notification_subject",
        return_value: alert.notification_subject,
        auto_notification_logic: {
          triggered_for: alert.critical? || alert.affects_all_users? ? "all active users" : "admins only",
          notification_type: case alert.severity
                             when "critical" then "error"
                             when "high" then "warning"
                             when "medium" then "warning"
                             else "info"
                             end
        }
      }
    })
  end

  def affected_users_summary(alert)
    notifications = alert.notifications.includes(:user)
    users = notifications.map(&:user).uniq

    {
      total_users: users.count,
      by_role: users.group_by(&:role).transform_values(&:count),
      notification_stats: {
        total_sent: notifications.count,
        read: notifications.select(&:read?).count,
        unread: notifications.reject(&:read?).count
      }
    }
  end
end
