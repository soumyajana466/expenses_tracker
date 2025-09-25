Rails.application.routes.draw do
  root 'dashboard#index'
  
  resources :dashboard, only: [:index]
  
  resources :user_groups do
    member do
      get :members
      post :add_member
      delete :remove_member
    end
  end
  
  resources :users do
    collection do
      get :by_role
      get :summary
    end
    resources :contribution_plans, except: [:index]
  end
  
  resources :contribution_plans do
    collection do
      get :by_frequency
      get :summary
    end
  end
  
  resources :expenses do
    member do
      patch :approve
      patch :reject
    end
    collection do
      get :pending
      get :summary
    end
  end
  
  resources :inward_transactions
  resources :outward_transactions
  resources :central_funds

  # API versioning (optional for future use)
  namespace :api do
    namespace :v1 do
      # Future API versioned routes can go here
    end
  end
end
