# frozen_string_literal: true

module Editor
  class ApplicationController < ActionController::Base
    helper DesignSystem::StylesheetUrlHelper
  end
end
