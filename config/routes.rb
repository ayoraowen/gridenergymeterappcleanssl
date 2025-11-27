Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"

  resources :users, only: [:create]

  post '/login', to: 'sessions#create'

  post '/meters', to: 'meters#create'

  get '/meters', to: 'meters#index'

  get '/meters/:id', to: 'meters#show', as: 'meter'

  put '/meters/:id', to: 'meters#update'

  post '/behaviors', to: 'behaviors#create'

  get '/behaviors', to: 'behaviors#index'

  get '/behaviors/:id', to: 'behaviors#show', as: 'behavior'

  put '/behaviors/:id', to: 'behaviors#update'

  get "/me", to: "sessions#me"


end
