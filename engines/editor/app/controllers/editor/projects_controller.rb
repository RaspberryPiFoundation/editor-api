# frozen_string_literal: true

require 'project_loader'

module Editor
  class ProjectsController < ApplicationController
    before_action :require_user, only: :index

    def index
      @projects = personal_projects
    end

    def show
      @project = ProjectLoader.new(params[:identifier], [current_locale]).load
      raise ActiveRecord::RecordNotFound unless @project && can?(:show, @project)
    end

    private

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
