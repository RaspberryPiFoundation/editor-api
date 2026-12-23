# frozen_string_literal: true

require 'project_loader'

module Editor
  class EmbeddedViewerController < ApplicationController
    include Editor::AccessTokenHandoff

    layout 'editor/embedded'
    helper_method :browser_preview?

    skip_before_action :refresh_token_if_expiring, unless: :browser_preview?
    before_action :allow_embedding_in_other_sites, unless: :browser_preview?

    def show
      @project = ProjectLoader.new(params[:identifier], [current_locale]).load
      return render :not_found, status: :not_found unless @project && can?(:show, @project)

      set_access_token_for_editor if browser_preview?
    end

    private

    def browser_preview?
      params[:browserPreview] == 'true'
    end

    def current_ability
      @current_ability ||= ::Ability.new(browser_preview? ? current_user : nil)
    end

    def allow_embedding_in_other_sites
      response.headers.delete('X-Frame-Options')
      response.headers['Cross-Origin-Resource-Policy'] = 'cross-origin'
    end
  end
end
