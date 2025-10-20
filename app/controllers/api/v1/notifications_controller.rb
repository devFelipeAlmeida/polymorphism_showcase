class Api::V1::NotificationsController < ApplicationController
  before_action :set_notification, only: [ :show, :update, :destroy, :mark_as_read, :mark_as_unread ]
  before_action :set_user, only: [ :index, :create ]

  def index
    @notifications = @user.notifications.includes(:notifiable).recent

    @notifications = @notifications.where(notification_type: params[:type]) if params[:type].present?
    @notifications = @notifications.where(notifiable_type: params[:notifiable_type]) if params[:notifiable_type].present?
    @notifications = filter_by_read_status(@notifications, params[:read_status]) if params[:read_status].present?

    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 20
    offset = (page - 1) * per_page

    @notifications = @notifications.limit(per_page).offset(offset)

    render json: {
      notifications: @notifications.map { |notification| notification_details(notification) },
      meta: {
        current_page: page,
        per_page: per_page,
        total_count: @user.notifications.count,
        unread_count: @user.notifications.unread.count,
        filters_applied: {
          type: params[:type],
          notifiable_type: params[:notifiable_type],
          read_status: params[:read_status]
        }
      }
    }
  end

  def show
    render json: {
      notification: notification_details(@notification),
      polymorphic_details: polymorphic_object_details(@notification.notifiable)
    }
  end

  def create
    @notification = @user.notifications.build(notification_params)

    if @notification.save
      render json: {
        notification: notification_details(@notification),
        message: "Notification created successfully"
      }, status: :created
    else
      render json: {
        errors: @notification.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def update
    if @notification.update(notification_params.except(:notifiable_type, :notifiable_id))
      render json: {
        notification: notification_details(@notification),
        message: "Notification updated successfully"
      }
    else
      render json: {
        errors: @notification.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def destroy
    if @notification.destroy
      render json: { message: "Notification removed successfully" }
    else
      render json: {
        errors: [ "Unable to remove notification" ]
      }, status: :unprocessable_entity
    end
  end

  def mark_as_read
    @notification.mark_as_read!
    render json: {
      notification: notification_details(@notification),
      message: "Notification marked as read"
    }
  end

  def mark_as_unread
    @notification.mark_as_unread!
    render json: {
      notification: notification_details(@notification),
      message: "Notification marked as unread"
    }
  end

  def polymorphic_stats
    stats = Notification.includes(:notifiable)
                       .group(:notifiable_type)
                       .group(:notification_type)
                       .count

    polymorphic_examples = {}

    %w[Order Message SystemAlert].each do |type|
      notifications = Notification.includes(:notifiable)
                                 .where(notifiable_type: type)
                                 .recent
                                 .limit(3)

      polymorphic_examples[type] = notifications.map do |notification|
        {
          notification: notification_details(notification),
          polymorphic_object: polymorphic_object_details(notification.notifiable)
        }
      end
    end

    render json: {
      statistics: stats,
      polymorphic_examples: polymorphic_examples,
      total_notifications: Notification.count,
      types_summary: {
        "Order" => "Order-related notifications (status changes, etc.)",
        "Message" => "Notifications for messages between users",
        "SystemAlert" => "System alerts (security, maintenance, etc.)"
      }
    }
  end

  private

  def set_notification
    @notification = Notification.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Notification not found" }, status: :not_found
  end

  def set_user
    @user = User.find(params[:user_id]) if params[:user_id]
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  def notification_params
    params.require(:notification).permit(:title, :content, :notification_type, :notifiable_type, :notifiable_id)
  end

  def filter_by_read_status(notifications, status)
    case status
    when "read"
      notifications.read
    when "unread"
      notifications.unread
    else
      notifications
    end
  end

  def notification_details(notification)
    {
      id: notification.id,
      title: notification.title,
      content: notification.content,
      notification_type: notification.notification_type,
      read: notification.read?,
      read_at: notification.read_at,
      created_at: notification.created_at,
      updated_at: notification.updated_at,
      user: {
        id: notification.user.id,
        name: notification.user.name,
        email: notification.user.email
      },
      notifiable: {
        type: notification.notifiable_type,
        id: notification.notifiable_id,
        subject_description: notification.subject_description
      },
      contextual_data: notification.contextual_data
    }
  end

  def polymorphic_object_details(notifiable)
    return nil unless notifiable

    base_details = {
      type: notifiable.class.name,
      id: notifiable.id,
      created_at: notifiable.created_at,
      updated_at: notifiable.updated_at
    }

    case notifiable
    when Order
      base_details.merge({
        order_number: notifiable.order_number,
        status: notifiable.status,
        total_amount: notifiable.total_amount,
        description: notifiable.description,
        user: {
          id: notifiable.user.id,
          name: notifiable.user.name
        }
      })
    when Message
      base_details.merge({
        subject: notifiable.subject,
        body: notifiable.body,
        message_type: notifiable.message_type,
        read: notifiable.read?,
        sender: {
          id: notifiable.sender.id,
          name: notifiable.sender.name
        },
        recipient: {
          id: notifiable.recipient.id,
          name: notifiable.recipient.name
        }
      })
    when SystemAlert
      base_details.merge({
        title: notifiable.title,
        description: notifiable.description,
        severity: notifiable.severity,
        category: notifiable.category,
        resolved: notifiable.resolved?,
        resolved_at: notifiable.resolved_at,
        auto_resolve: notifiable.auto_resolve
      })
    else
      base_details
    end
  end
end
