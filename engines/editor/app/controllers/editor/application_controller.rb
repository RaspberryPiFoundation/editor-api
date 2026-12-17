# frozen_string_literal: true

module Editor
  class ApplicationController < ActionController::Base
    include RpiAuth::Controllers::CurrentUser
    include Editor::AutoRefreshingToken

    helper DesignSystem::StylesheetUrlHelper
    helper_method :current_locale

    private

    def current_locale
      params.fetch(:locale, 'en')
    end
  end
end
