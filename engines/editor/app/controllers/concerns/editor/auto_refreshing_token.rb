# frozen_string_literal: true

module Editor
  module AutoRefreshingToken
    extend ActiveSupport::Concern

    REFRESH_WINDOW_IN_SECONDS = 60

    included do
      before_action :refresh_token_if_expiring
    end

    private

    def refresh_token_if_expiring
      return if RpiAuth.configuration.bypass_auth || current_user&.refresh_token.blank?
      return if Time.current.to_i + REFRESH_WINDOW_IN_SECONDS <= current_user.expires_at.to_i

      self.current_user = TokenRefresher.call(current_user)
    rescue OAuth2::Error => e
      Sentry.capture_exception(e) unless e.code == 'invalid_grant'
      reset_session
    end
  end
end
