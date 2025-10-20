class Api::V1::UsersController < ApplicationController
  before_action :set_user, only: [ :show, :update, :destroy ]

  def index
    @users = User.all.includes(:notifications)

    @users = @users.where(role: params[:role]) if params[:role].present?
    @users = @users.where(active: params[:active]) if params[:active].present?

    render json: {
      users: @users.map { |user| user_with_stats(user) },
      meta: {
        total_count: @users.count,
        active_count: @users.where(active: true).count
      }
    }
  end

  def show
    render json: {
      user: user_with_full_details(@user),
      notifications_summary: notifications_summary(@user)
    }
  end

  def create
    @user = User.new(user_params)

    if @user.save
      render json: {
        user: user_with_stats(@user),
        message: "User created successfully"
      }, status: :created
    else
      render json: {
        errors: @user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def update
    if @user.update(user_params)
      render json: {
        user: user_with_stats(@user),
        message: "User updated successfully"
      }
    else
      render json: {
        errors: @user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def destroy
    if @user.destroy
      render json: { message: "User removed successfully" }
    else
      render json: {
        errors: [ "Unable to remove user" ]
      }, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  def user_params
    params.require(:user).permit(:name, :email, :role, :active)
  end

  def user_with_stats(user)
    {
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      active: user.active,
      full_name: user.full_name,
      admin: user.admin?,
      created_at: user.created_at,
      notifications_count: user.notifications.count,
      unread_notifications_count: user.notifications.unread.count,
      orders_count: user.orders.count,
      sent_messages_count: user.sent_messages.count,
      received_messages_count: user.received_messages.count
    }
  end

  def user_with_full_details(user)
    user_with_stats(user).merge({
      recent_orders: user.orders.limit(5).map { |order|
        {
          id: order.id,
          order_number: order.order_number,
          status: order.status,
          total_amount: order.total_amount,
          created_at: order.created_at
        }
      },
      recent_messages: user.received_messages.limit(5).map { |message|
        {
          id: message.id,
          subject: message.subject,
          sender: message.sender.name,
          message_type: message.message_type,
          read: message.read?,
          created_at: message.created_at
        }
      }
    })
  end

  def notifications_summary(user)
    notifications = user.notifications.includes(:notifiable)

    {
      total: notifications.count,
      unread: notifications.unread.count,
      by_type: notifications.count_by_type,
      by_notifiable_type: notifications.count_by_notifiable_type,
      recent: notifications.recent.limit(10).map { |notification|
        {
          id: notification.id,
          title: notification.title,
          content: notification.content,
          notification_type: notification.notification_type,
          read: notification.read?,
          notifiable_type: notification.notifiable_type,
          notifiable_id: notification.notifiable_id,
          subject_description: notification.subject_description,
          contextual_data: notification.contextual_data,
          created_at: notification.created_at
        }
      }
    }
  end
end
