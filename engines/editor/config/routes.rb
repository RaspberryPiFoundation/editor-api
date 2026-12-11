# frozen_string_literal: true

Editor::Engine.routes.draw do
  get 'manifest.json', to: 'manifests#show', as: :manifest, defaults: { format: :json }
  get 'logout', to: 'sessions#destroy', as: :logout

  root to: 'home#show'
end
