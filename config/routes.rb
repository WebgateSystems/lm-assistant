Rails.application.routes.draw do
  mount Rswag::Api::Engine => '/api-docs'
  mount Rswag::Ui::Engine => '/api-docs'

  get 'up' => 'rails/health#show', as: :rails_health_check

  namespace :api do
    namespace :v1 do
      namespace :assistant do
        resources :translations, only: :create
        resources :transcript_articles, path: 'transcripts/articles', only: :create
        resources :comment_moderations, path: 'comments/moderations', only: :create
        resources :tasks, only: :create
      end

      post '/supports/reply', to: 'supports#reply'

      resource :session, only: :create
      resources :access_tokens, except: :show
    end
  end

  get 'health', to: 'public#spinup_status'
  get 'version', to: 'public#version'
  root 'public#spinup_status'
end
