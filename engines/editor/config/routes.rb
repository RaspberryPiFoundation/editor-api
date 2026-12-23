# frozen_string_literal: true

Editor::Engine.routes.draw do
  get 'manifest.json', to: 'manifests#show', as: :manifest, defaults: { format: :json }
  get 'logout', to: 'sessions#destroy', as: :logout

  scope ':locale', locale: Regexp.union(Editor::LOCALES.keys) do
    get '/', to: 'home#show', as: :home
    resources :projects, only: %i[index show], param: :identifier
    resources :projects, only: %i[update destroy], as: :personal_projects
  end

  root to: redirect(path: '/en')
end
