# frozen_string_literal: true

class AdminAuthSetup
  SCOPE = 'openid email profile roles force-consent'

  def self.call(options)
    options[:scope] = SCOPE
    options[:client_auth_method] = :basic
    options[:client_options] = options[:client_options].merge(
      identifier: ENV.fetch('HYDRA_CLIENT_ID', nil),
      secret: ENV.fetch('HYDRA_CLIENT_SECRET', nil),
      redirect_uri: URI.join(RpiAuth.configuration.host_url, RpiAuth::Engine::CALLBACK_PATH).to_s
    )
  end
end
