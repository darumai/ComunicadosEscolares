Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resources :announcements do
    member do
      post :send_announcement, path: :send
      get :stats
    end
  end

  resources :announcement_deliveries, only: [:index] do
    member do
      patch :read
    end
  end
end
