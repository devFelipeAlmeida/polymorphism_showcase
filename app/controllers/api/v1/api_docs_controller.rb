class Api::V1::ApiDocsController < ApplicationController
  def index
    render json: {
      api_info: {
        name: "Polymorphism Showcase API",
        version: "1.0",
        description: "A Rails API that demonstrates polymorphism through a notification system",
        author: "Developed to demonstrate advanced Rails concepts",
        documentation_url: "#{request.base_url}/api/v1"
      },
      polymorphism_concept: {
        title: "Polymorphism in Rails",
        description: "This project demonstrates how to use polymorphism with Active Record to create flexible relationships",
        implementation: "Notification belongs_to :notifiable, polymorphic: true",
        benefits: [
          "Single notifications table for multiple object types",
          "Interface comum para diferentes comportamentos",
          "Extensibility - easy to add new notifiable types",
          "Efficient queries with polymorphic indices"
        ]
      },
      polymorphic_models: {
        notification: {
          description: "Main model demonstrating polymorphism",
          polymorphic_association: "belongs_to :notifiable, polymorphic: true",
          interface_methods: [ "subject_description", "contextual_data" ],
          database_fields: [ "notifiable_type", "notifiable_id" ]
        },
        notifiable_types: {
          order: {
            interface_method: "notification_subject",
            auto_notifications: "Created when order status changes",
            contextual_data: [ "order_number", "status", "total_amount" ]
          },
          message: {
            interface_method: "notification_subject",
            auto_notifications: "Created when new message is sent",
            contextual_data: [ "sender", "recipient", "message_type" ]
          },
          system_alert: {
            interface_method: "notification_subject",
            auto_notifications: "Created for relevant users based on severity",
            contextual_data: [ "severity", "category", "auto_resolve" ]
          }
        }
      },
      endpoints: {
        users: {
          base_path: "/api/v1/users",
          description: "Manage users and view notification statistics",
          methods: [ "GET", "POST", "PUT", "DELETE" ],
          nested_resources: [ "notifications", "orders", "messages" ]
        },
        notifications: {
          base_path: "/api/v1/notifications",
          description: "Endpoint principal para demonstrar polimorfismo",
          special_endpoints: {
            polymorphic_stats: "GET /api/v1/notifications/polymorphic_stats",
            mark_as_read: "PATCH /api/v1/notifications/:id/mark_as_read"
          },
          demonstrates: [ "Polymorphic relationships", "Common interface", "Contextual data" ]
        },
        orders: {
          base_path: "/api/v1/orders",
          description: "Orders that generate automatic notifications",
          polymorphic_demo: "GET /api/v1/orders/polymorphic_demo",
          auto_notifications: "Callback after_update creates notifications when status changes"
        },
        messages: {
          base_path: "/api/v1/messages",
          description: "Messages between users with polymorphic notifications",
          polymorphic_demo: "GET /api/v1/messages/polymorphic_demo",
          special_features: [ "User conversations", "Different message types", "Auto-notifications" ]
        },
        system_alerts: {
          base_path: "/api/v1/system_alerts",
          description: "System alerts with intelligent notification rules",
          polymorphic_demo: "GET /api/v1/system_alerts/polymorphic_demo",
          notification_rules: {
            critical: "Notifies all active users",
            security_system: "Notifies all for security and system categories",
            default: "Notifies administrators only"
          }
        }
      },
      demo_workflow: {
        step_1: "POST /api/v1/users - Create users",
        step_2: "POST /api/v1/users/:id/orders - Create orders",
        step_3: "PUT /api/v1/orders/:id - Update status (generates automatic notification)",
        step_4: "GET /api/v1/notifications/polymorphic_stats - View polymorphic statistics",
        step_5: "GET /api/v1/orders/polymorphic_demo - See full polymorphism demo"
      },
      sample_requests: {
        create_user: {
          method: "POST",
          url: "/api/v1/users",
          body: {
            user: {
              name: "John Silva",
              email: "joao@exemplo.com",
              role: "user"
            }
          }
        },
        create_order: {
          method: "POST",
          url: "/api/v1/users/1/orders",
          body: {
            order: {
              total_amount: 99.90,
              description: "Test order"
            }
          }
        },
        update_order_status: {
          method: "PUT",
          url: "/api/v1/orders/1",
          body: {
            order: {
              status: "shipped"
            }
          },
          note: "This will automatically create a polymorphic notification!"
        },
        create_system_alert: {
          method: "POST",
          url: "/api/v1/system_alerts",
          body: {
            system_alert: {
              title: "Scheduled Maintenance",
              description: "The system will be unavailable for 2 hours",
              severity: "high",
              category: "maintenance"
            }
          },
          note: "Will create notifications for all admins automatically"
        }
      },
      database_insights: {
        polymorphic_table: {
          table: "notifications",
          key_columns: {
            notifiable_type: "Stores the class name (Order, Message, SystemAlert)",
            notifiable_id: "Stores the specific record ID",
            user_id: "User who receives the notification"
          },
          indexes: [
            "notifiable_type + notifiable_id (polymorphic)",
            "user_id + read_at (user queries)",
            "notification_type (filtros)",
            "created_at (ordering)"
          ]
        }
      },
      advanced_features: {
        contextual_data: "Method that returns specific data based on polymorphic type",
        interface_methods: "Each notifiable type implements notification_subject",
        automatic_callbacks: "Notifications created automatically via model callbacks",
        query_optimization: "Optimized indices for polymorphic queries",
        business_rules: "Different notification rules by type and context"
      },
      try_it_out: {
        quick_start: "Use the endpoint /api/v1/notifications/polymorphic_stats to see data in action",
        full_demo: "Visit the *_polymorphic_demo endpoints to see complete explanations",
        test_data: "Execute 'rails db:seed' para popular com dados de exemplo"
      }
    }
  end
end
