Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API v1 routes
  namespace :api do
    namespace :v1 do
      # Users and their nested resources
      resources :users do
        resources :notifications, only: [:index, :create]
        resources :orders, only: [:index, :create]
        resources :messages, only: [:index, :create] do
          collection do
            get :sent
            get :received
          end
        end
      end

      # Independent notification management
      resources :notifications, except: [:index, :create] do
        member do
          patch :mark_as_read
          patch :mark_as_unread
        end
        collection do
          get :polymorphic_stats
        end
      end

      # Order management
      resources :orders, except: [:index, :create] do
        collection do
          get :polymorphic_demo
        end
      end

      # Message management
      resources :messages, except: [:index, :create] do
        member do
          patch :mark_as_read
        end
        collection do
          get :polymorphic_demo
        end
      end

      # Conversation endpoint
      get 'messages/conversation/:user1_id/:user2_id', to: 'messages#conversation'

      # System alerts
      resources :system_alerts do
        member do
          patch :resolve
        end
        collection do
          get :critical
          get :polymorphic_demo
        end
      end

      # Root endpoint with API documentation
      root to: 'api_docs#index'
    end
  end

  # Defines the root path route ("/")
  root "api/v1/api_docs#index"
end
