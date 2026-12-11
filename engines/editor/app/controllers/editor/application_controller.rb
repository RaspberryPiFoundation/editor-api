# frozen_string_literal: true

module Editor
  class ApplicationController < ActionController::Base
    include RpiAuth::Controllers::CurrentUser
    include Editor::AutoRefreshingToken

    helper DesignSystem::StylesheetUrlHelper
  end
end
