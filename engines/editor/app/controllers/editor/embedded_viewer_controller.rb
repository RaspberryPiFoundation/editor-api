# frozen_string_literal: true

require 'project_loader'

module Editor
  class EmbeddedViewerController < ApplicationController
    layout 'editor/embedded'

    skip_before_action :refresh_token_if_expiring
    before_action :allow_embedding_in_other_sites

    def show
      @project = ProjectLoader.new(params[:identifier], [current_locale]).load
      raise ActiveRecord::RecordNotFound unless @project && can?(:show, @project)
    end

    private

    def current_ability
      @current_ability ||= ::Ability.new(nil)
    end

    def allow_embedding_in_other_sites
      response.headers.delete('X-Frame-Options')
      response.headers['Cross-Origin-Resource-Policy'] = 'cross-origin'
    end
  end
end
