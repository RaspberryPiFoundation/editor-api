# frozen_string_literal: true

module Editor
  class AuthSetup
    SCOPE = 'openid email profile force-consent allow-u13-login roles'
    BRAND = 'editor'

    def self.call(env)
      return unless HostConstraint.matches?(Rack::Request.new(env))

      options = env['omniauth.strategy'].options
      options[:scope] = SCOPE
      options[:extra_authorize_params] = { brand: BRAND }
      options[:client_auth_method] = :none
      options[:pkce] = true
      options[:client_options] = options[:client_options].merge(
        identifier: ENV.fetch('EDITOR_HYDRA_CLIENT_ID'),
        secret: nil,
        redirect_uri: URI.join(ENV.fetch('EDITOR_HOST_URL'), RpiAuth::Engine::CALLBACK_PATH).to_s
      )
    end
  end
end
