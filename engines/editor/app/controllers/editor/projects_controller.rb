# frozen_string_literal: true

module Editor
  class ProjectsController < ApplicationController
    before_action :require_user

    def index
      @projects = personal_projects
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
