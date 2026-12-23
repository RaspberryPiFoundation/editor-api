# frozen_string_literal: true

module Editor
  module AccessTokenHandoff
    private

    def set_access_token_for_editor
      return unless current_user

      cookies[ProjectsHelper::ACCESS_TOKEN_COOKIE] = {
        value: current_user.token,
        path: request.path,
        expires: 1.minute,
        same_site: :strict,
        secure: request.ssl?
      }
    end
  end
end
