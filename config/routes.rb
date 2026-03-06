Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "articles#index"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  resources :articles, only: [:index, :show], param: :slug
  resources :tags, only: [:index, :show], param: :name

  namespace :admin do
    resources :articles, param: :slug do
      member do
        patch :toggle_status
      end
    end
    resources :uploads, only: [:create]
    post "preview", to: "previews#create"
  end
end
