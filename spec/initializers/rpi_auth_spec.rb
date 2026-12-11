# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'RpiAuth setup' do # rubocop:disable RSpec/DescribeClass
  around do |example|
    ClimateControl.modify(
      EDITOR_HOST_URL: 'https://editor.example.com',
      EDITOR_HYDRA_CLIENT_ID: 'editor-app',
      HYDRA_CLIENT_ID: 'editor-dashboard',
      HYDRA_CLIENT_SECRET: 'dashboard-secret'
    ) { example.run }
  end

  let(:strategy) do
    OmniAuth::Strategies::OpenIDConnect.new(nil, client_options: { host: 'auth.example.com' })
  end

  def setup_strategy_for(url)
    RpiAuth.configuration.setup.call(Rack::MockRequest.env_for(url).merge('omniauth.strategy' => strategy))
  end

  it 'uses the Code Editor client, scope and brand on the editor host' do
    setup_strategy_for('https://editor.example.com/auth/rpi')

    expect(strategy.options).to include(
      scope: 'openid email profile force-consent allow-u13-login roles offline',
      extra_authorize_params: { 'brand' => 'editor' },
      client_auth_method: :none,
      pkce: true
    )
    expect(strategy.options.client_options).to include(
      identifier: 'editor-app',
      secret: nil,
      redirect_uri: 'https://editor.example.com/rpi_auth/auth/callback',
      host: 'auth.example.com'
    )
  end

  it 'uses the admin dashboard client and scope on other hosts' do
    setup_strategy_for('https://editor-api.example.com/auth/rpi')

    expect(strategy.options).to include(
      scope: 'openid email profile roles force-consent',
      client_auth_method: :basic,
      pkce: false
    )
    expect(strategy.options.client_options).to include(
      identifier: 'editor-dashboard',
      secret: 'dashboard-secret',
      redirect_uri: "#{RpiAuth.configuration.host_url}/rpi_auth/auth/callback",
      host: 'auth.example.com'
    )
  end
end
