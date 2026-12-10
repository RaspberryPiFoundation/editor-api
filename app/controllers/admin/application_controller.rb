# frozen_string_literal: true

module Admin
  class ApplicationController < Administrate::ApplicationController
    include RpiAuth::Controllers::CurrentUser

    before_action :authenticate_admin

    def authenticate_admin
      redirect_to '/', alert: I18n.t('errors.admin.unauthorized') unless current_user&.admin?
    end
  end
end
