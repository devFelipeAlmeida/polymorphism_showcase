class Api::V1::OrdersController < ApplicationController
  before_action :set_order, only: [ :show, :update, :destroy ]
  before_action :set_user, only: [ :index, :create ]

  def index
    @orders = @user.orders.includes(:notifications)

    @orders = @orders.where(status: params[:status]) if params[:status].present?

    render json: {
      orders: @orders.map { |order| order_with_notifications(order) },
      meta: {
        total_count: @orders.count,
        status_summary: @user.orders.group(:status).count
      }
    }
  end

  def show
    render json: {
      order: order_with_full_details(@order),
      notifications: @order.notifications.recent.map { |notification|
        {
          id: notification.id,
          title: notification.title,
          content: notification.content,
          notification_type: notification.notification_type,
          read: notification.read?,
          created_at: notification.created_at
        }
      }
    }
  end

  def create
    @order = @user.orders.build(order_params)
    @order.order_number = generate_order_number

    if @order.save
      render json: {
        order: order_with_notifications(@order),
        message: "Order created successfully"
      }, status: :created
    else
      render json: {
        errors: @order.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def update
    old_status = @order.status

    if @order.update(order_params.except(:order_number))
      new_notification = @order.notifications.where("created_at > ?", 1.minute.ago).first

      render json: {
        order: order_with_notifications(@order),
        message: "Order updated successfully",
        status_change: {
          from: old_status,
          to: @order.status,
          automatic_notification_created: new_notification.present?
        }
      }
    else
      render json: {
        errors: @order.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def destroy
    if @order.destroy
      render json: { message: "Order removed successfully" }
    else
      render json: {
        errors: [ "Unable to remove order" ]
      }, status: :unprocessable_entity
    end
  end

  def polymorphic_demo
    orders_with_notifications = Order.includes(:notifications, :user)
                                    .joins(:notifications)
                                    .distinct
                                    .limit(5)

    demo_data = orders_with_notifications.map do |order|
      {
        order: {
          id: order.id,
          order_number: order.order_number,
          status: order.status,
          total_amount: order.total_amount,
          notification_subject: order.notification_subject
        },
        polymorphic_notifications: order.notifications.map do |notification|
          {
            id: notification.id,
            title: notification.title,
            content: notification.content,
            notifiable_type: notification.notifiable_type,
            notifiable_id: notification.notifiable_id,
            contextual_data: notification.contextual_data
          }
        end
      }
    end

    render json: {
      demo_explanation: {
        concept: "Polymorphism in Rails",
        description: "This endpoint demonstrates how an Order can have associated polymorphic notifications",
        polymorphic_relationship: "Notification belongs_to :notifiable, polymorphic: true",
        interface_method: "notification_subject - implementado por cada modelo notifiable"
      },
      data: demo_data
    }
  end

  private

  def set_order
    @order = Order.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Order not found" }, status: :not_found
  end

  def set_user
    @user = User.find(params[:user_id]) if params[:user_id]
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  def order_params
    params.require(:order).permit(:status, :total_amount, :description)
  end

  def generate_order_number
    "ORD#{Time.current.strftime('%Y%m%d')}#{sprintf('%04d', Order.count + 1)}"
  end

  def order_with_notifications(order)
    {
      id: order.id,
      order_number: order.order_number,
      status: order.status,
      status_color: order.status_color,
      total_amount: order.total_amount,
      description: order.description,
      can_be_cancelled: order.can_be_cancelled?,
      created_at: order.created_at,
      updated_at: order.updated_at,
      user: {
        id: order.user.id,
        name: order.user.name
      },
      notifications_count: order.notifications.count,
      unread_notifications_count: order.notifications.joins(:user).where(users: { id: order.user.id }).where(read_at: nil).count
    }
  end

  def order_with_full_details(order)
    order_with_notifications(order).merge({
      notification_subject: order.notification_subject,
      polymorphic_interface_demo: {
        explanation: "This method is part of the polymorphic interface that Order implements",
        method_name: "notification_subject",
        return_value: order.notification_subject
      }
    })
  end
end
