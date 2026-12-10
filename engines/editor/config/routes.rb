# frozen_string_literal: true

Editor::Engine.routes.draw do
  get 'manifest.json', to: 'manifests#show', as: :manifest, defaults: { format: :json }

  root to: 'home#show'
end
