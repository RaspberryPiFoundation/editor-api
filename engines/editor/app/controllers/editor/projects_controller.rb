# frozen_string_literal: true

require 'project_loader'

module Editor
  class ProjectsController < ApplicationController
    PAGE_SIZE = 20

    before_action :require_user, except: :show

    def index
      @projects = personal_projects.page(params[:page]).per(PAGE_SIZE).without_count
    end

    def show
      @project = ProjectLoader.new(params[:identifier], [current_locale]).load
      raise ActiveRecord::RecordNotFound unless @project && can?(:show, @project)

      set_access_token_for_editor if current_user
    end

    def update
      project = personal_projects.find(params.expect(:id))
      authorize! :update, project

      project.update!(params.expect(project: [:name]))
      redirect_to projects_path, notice: t('.renamed')
    end

    def destroy
      project = personal_projects.find(params.expect(:id))
      authorize! :destroy, project

      project.destroy!
      redirect_to projects_path
    end

    private

    def themed?
      action_name == 'show'
    end

    def set_access_token_for_editor
      cookies[ProjectsHelper::ACCESS_TOKEN_COOKIE] = {
        value: current_user.token,
        path: request.path,
        expires: 1.minute,
        same_site: :strict,
        secure: request.ssl?
      }
    end

    def require_user
      redirect_to home_path unless current_user
    end

    def personal_projects
      Project.accessible_by(current_ability, :show)
             .where(user_id: current_user.id, school_id: nil, lesson_id: nil)
             .order(updated_at: :desc)
    end
  end
end
