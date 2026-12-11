# frozen_string_literal: true

module Editor
  class HomeController < ApplicationController
    def show
      @projects = current_user ? Project.where(user_id: current_user.id, school_id: nil).order(updated_at: :desc) : Project.none
    end
  end
end
