# frozen_string_literal: true

module Editor
  class ApplicationController < ActionController::Base
    include RpiAuth::Controllers::CurrentUser
    include Editor::AutoRefreshingToken

    helper DesignSystem::StylesheetUrlHelper
    helper_method :current_locale, :themed?, :saved_theme, :app_theme

    THEMES = %w[light dark].freeze

    private

    def current_locale
      params.fetch(:locale, 'en')
    end

    def themed?
      false
    end

    def saved_theme
      cookies[:theme].presence_in(THEMES)
    end

    def app_theme
      (saved_theme if themed?) || 'light'
    end
  end
end
