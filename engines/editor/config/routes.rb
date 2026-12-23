# frozen_string_literal: true

Editor::Engine.routes.draw do
  get 'manifest.json', to: 'manifests#show', as: :manifest, defaults: { format: :json }
  get 'logout', to: 'sessions#destroy', as: :logout

  scope ':locale', locale: Regexp.union(Editor::LOCALES.keys) do
    get '/', to: 'home#show', as: :home
    resources :projects, only: %i[index show], param: :identifier
  end

  get ':locale/embed/viewer/:identifier', to: 'embedded_viewer#show', as: :embedded_viewer

  root to: redirect(path: '/en')
end
