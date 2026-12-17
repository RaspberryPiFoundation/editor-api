# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::AutoRefreshingToken do
  around do |example|
    ClimateControl.modify(EDITOR_HOST_URL: 'https://editor.example.com', EDITOR_HYDRA_CLIENT_ID: 'editor-app') do
      example.run
    end
  end

  let(:user) { build(:user, refresh_token: 'old-refresh-token', expires_at: 30.seconds.from_now.to_i) }
  let(:token_endpoint) { RpiAuth.configuration.token_endpoint.to_s }

  before do
    host! 'editor.example.com'
    sign_in(user)
  end

  it 'refreshes the access token when it is about to expire' do
    stub_request(:post, token_endpoint)
      .with(body: hash_including(grant_type: 'refresh_token', refresh_token: 'old-refresh-token', client_id: 'editor-app'))
      .to_return(
        headers: { 'Content-Type' => 'application/json' },
        body: { access_token: 'new-token', refresh_token: 'new-refresh-token', expires_in: 3600 }.to_json
      )

    get '/en'

    expect(session[:current_user]).to include('token' => 'new-token', 'refresh_token' => 'new-refresh-token')
  end

  it 'logs the user out when the token cannot be refreshed' do
    stub_request(:post, token_endpoint).to_return(
      status: 400, headers: { 'Content-Type' => 'application/json' }, body: { error: 'invalid_grant' }.to_json
    )

    get '/en'

    expect(response.body).to include('logged-in="false"')
  end

  it 'reports refresh errors other than invalid grant to Sentry' do
    allow(Sentry).to receive(:capture_exception)
    stub_request(:post, token_endpoint).to_return(
      status: 401, headers: { 'Content-Type' => 'application/json' }, body: { error: 'invalid_client' }.to_json
    )

    get '/en'

    expect(Sentry).to have_received(:capture_exception).with(an_instance_of(OAuth2::Error))
  end

  it 'does not report invalid grant errors to Sentry' do
    allow(Sentry).to receive(:capture_exception)
    stub_request(:post, token_endpoint).to_return(
      status: 400, headers: { 'Content-Type' => 'application/json' }, body: { error: 'invalid_grant' }.to_json
    )

    get '/en'

    expect(Sentry).not_to have_received(:capture_exception)
  end
end
