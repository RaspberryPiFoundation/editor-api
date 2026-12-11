# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::AuthSetup do
  describe '.call' do
    around do |example|
      ClimateControl.modify(EDITOR_HOST_URL: 'https://editor.example.com', EDITOR_HYDRA_CLIENT_ID: 'editor-app') do
        example.run
      end
    end

    let(:strategy) do
      OmniAuth::Strategies::OpenIDConnect.new(
        nil,
        scope: 'openid email profile roles force-consent',
        client_auth_method: :basic,
        client_options: {
          identifier: 'editor-dashboard',
          secret: 'secret',
          redirect_uri: 'https://editor-api.example.com/rpi_auth/auth/callback',
          host: 'auth.example.com'
        }
      )
    end

    def env_for(url)
      Rack::MockRequest.env_for(url).merge('omniauth.strategy' => strategy)
    end

    it 'uses the Code Editor client, scope and brand on the editor host' do
      described_class.call(env_for('https://editor.example.com/auth/rpi'))

      expect(strategy.options).to include(
        scope: 'openid email profile force-consent allow-u13-login roles',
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

    it 'leaves the options unchanged on other hosts' do
      expect { described_class.call(env_for('https://editor-api.example.com/auth/rpi')) }
        .not_to(change { strategy.options.to_h })
    end
  end
end
