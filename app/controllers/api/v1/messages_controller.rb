class Api::V1::MessagesController < ApplicationController
  before_action :set_message, only: [ :show, :update, :destroy, :mark_as_read ]
  before_action :set_user, only: [ :index, :create, :sent, :received ]

  def index
    @messages = Message.where(
      "sender_id = ? OR recipient_id = ?",
      @user.id, @user.id
    ).includes(:sender, :recipient, :notifications)

    @messages = @messages.where(message_type: params[:type]) if params[:type].present?
    @messages = @messages.where(read_at: nil) if params[:unread] == "true"

    render json: {
      messages: @messages.order(created_at: :desc).map { |message| message_with_notifications(message) },
      meta: {
        total_count: @messages.count,
        unread_count: @user.received_messages.unread.count,
        sent_count: @user.sent_messages.count,
        received_count: @user.received_messages.count
      }
    }
  end

  def sent
    @messages = @user.sent_messages.includes(:recipient, :notifications)
    render json: {
      sent_messages: @messages.order(created_at: :desc).map { |message| message_with_notifications(message) }
    }
  end

  def received
    @messages = @user.received_messages.includes(:sender, :notifications)
    @messages = @messages.unread if params[:unread_only] == "true"

    render json: {
      received_messages: @messages.order(created_at: :desc).map { |message| message_with_notifications(message) }
    }
  end

  def show
    render json: {
      message: message_with_full_details(@message),
      notifications: @message.notifications.map { |notification|
        {
          id: notification.id,
          title: notification.title,
          content: notification.content,
          notification_type: notification.notification_type,
          user_id: notification.user_id,
          read: notification.read?,
          created_at: notification.created_at
        }
      }
    }
  end

  def create
    @message = @user.sent_messages.build(message_params)

    if @message.save
      render json: {
        message: message_with_notifications(@message),
        success_message: "Message sent successfully",
        automatic_notification: {
          created: true,
          explanation: "A polymorphic notification was automatically created for the recipient"
        }
      }, status: :created
    else
      render json: {
        errors: @message.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def update
    if @message.update(message_params.except(:sender_id, :recipient_id))
      render json: {
        message: message_with_notifications(@message),
        success_message: "Message updated successfully"
      }
    else
      render json: {
        errors: @message.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def destroy
    if @message.destroy
      render json: { message: "Message successfully removed" }
    else
      render json: {
        errors: [ "Unable to remove message" ]
      }, status: :unprocessable_entity
    end
  end

  def mark_as_read
    @message.mark_as_read!
    render json: {
      message: message_with_notifications(@message),
      success_message: "Message marked as read"
    }
  end

  def conversation
    user1 = User.find(params[:user1_id])
    user2 = User.find(params[:user2_id])

    @messages = Message.between_users(user1, user2)
                      .includes(:sender, :recipient, :notifications)
                      .order(:created_at)

    render json: {
      conversation: {
        participants: [
          { id: user1.id, name: user1.name, email: user1.email },
          { id: user2.id, name: user2.name, email: user2.email }
        ],
        messages: @messages.map { |message| message_with_notifications(message) },
        total_messages: @messages.count,
        polymorphic_notifications_count: @messages.joins(:notifications).count
      }
    }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "One or both users not found" }, status: :not_found
  end

  def polymorphic_demo
    messages_with_notifications = Message.includes(:notifications, :sender, :recipient)
                                        .joins(:notifications)
                                        .distinct
                                        .limit(5)

    demo_data = messages_with_notifications.map do |message|
      {
        message: {
          id: message.id,
          subject: message.subject,
          message_type: message.message_type,
          notification_subject: message.notification_subject
        },
        polymorphic_notifications: message.notifications.map do |notification|
          {
            id: notification.id,
            title: notification.title,
            notifiable_type: notification.notifiable_type,
            notifiable_id: notification.notifiable_id,
            contextual_data: notification.contextual_data
          }
        end
      }
    end

    render json: {
      demo_explanation: {
        concept: "Polymorphism with Messages",
        description: "Shows how messages use the polymorphic interface for notifications",
        polymorphic_benefits: [
          "One notifications table for all types",
          "Interface comum (notification_subject)",
          "Type-specific contextual data (contextual_data)",
          "Automatic callbacks to create notifications"
        ]
      },
      data: demo_data
    }
  end

  private

  def set_message
    @message = Message.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Message not found" }, status: :not_found
  end

  def set_user
    @user = User.find(params[:user_id]) if params[:user_id]
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  def message_params
    params.require(:message).permit(:recipient_id, :subject, :body, :message_type)
  end

  def message_with_notifications(message)
    {
      id: message.id,
      subject: message.subject,
      body: message.body,
      message_type: message.message_type,
      read: message.read?,
      read_at: message.read_at,
      urgent: message.urgent?,
      system_message: message.system_message?,
      created_at: message.created_at,
      updated_at: message.updated_at,
      sender: {
        id: message.sender.id,
        name: message.sender.name,
        email: message.sender.email
      },
      recipient: {
        id: message.recipient.id,
        name: message.recipient.name,
        email: message.recipient.email
      },
      notifications_count: message.notifications.count
    }
  end

  def message_with_full_details(message)
    message_with_notifications(message).merge({
      notification_subject: message.notification_subject,
      polymorphic_interface_demo: {
        explanation: "Polymorphic interface implemented by Message",
        method_name: "notification_subject",
        return_value: message.notification_subject,
        contextual_data_example: message.notifications.first&.contextual_data
      }
    })
  end
end
