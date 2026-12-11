# frozen_string_literal: true

RpiAuth.configure do |config|
  config.auth_url = ENV.fetch('HYDRA_PUBLIC_URL', 'http://localhost:9001')
  config.auth_token_url = ENV.fetch('HYDRA_PUBLIC_TOKEN_URL', nil)
  config.host_url = ENV.fetch('HOST_URL')
  config.identity_url = ENV.fetch('IDENTITY_PUBLIC_URL') { ENV.fetch('IDENTITY_URL', nil) }
  config.user_model = 'User'
  config.setup = lambda { |env|
    site_auth_setup = Editor::HostConstraint.matches?(Rack::Request.new(env)) ? Editor::AuthSetup : AdminAuthSetup
    site_auth_setup.call(env['omniauth.strategy'].options)
  }
  config.success_redirect = lambda {
    admin_on_admin_host = current_user&.admin? && Editor::NonEditorHostConstraint.matches?(request)
    admin_on_admin_host ? main_app.admin_root_path : main_app.root_path
  }
  config.bypass_auth = ENV['BYPASS_OAUTH'].present?
end

if ENV['BYPASS_OAUTH'].present?
  using RpiAuthBypass

  extra = RpiAuthBypass::DEFAULT_EXTRA.deep_merge(raw_info: { roles: 'editor-admin' })
  OmniAuth.config.add_rpi_mock(extra:)
end
