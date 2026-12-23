# frozen_string_literal: true

require 'project_loader'

module Editor
  class EmbeddedViewerController < ApplicationController
    layout 'editor/embedded'

    skip_before_action :refresh_token_if_expiring

    def show
      @project = ProjectLoader.new(params[:identifier], [current_locale]).load
      raise ActiveRecord::RecordNotFound unless @project && can?(:show, @project)
    end

    private

    def current_ability
      @current_ability ||= ::Ability.new(nil)
    end
  end
end
