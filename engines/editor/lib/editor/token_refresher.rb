# frozen_string_literal: true

module Editor
  class TokenRefresher
    def self.call(user)
      client = OAuth2::Client.new(
        ENV.fetch('EDITOR_HYDRA_CLIENT_ID'),
        nil,
        site: RpiAuth.configuration.auth_token_url,
        token_url: RpiAuth.configuration.token_endpoint.path,
        auth_scheme: :request_body
      )
      refreshed = OAuth2::AccessToken.new(client, user.token, refresh_token: user.refresh_token).refresh

      user.token = refreshed.token
      user.refresh_token = refreshed.refresh_token
      user.expires_at = refreshed.expires_at
      user
    end
  end
end
