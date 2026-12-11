# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::SessionsController do
  describe 'GET /logout' do
    around do |example|
      ClimateControl.modify(EDITOR_HOST_URL: 'https://editor.example.com', EDITOR_HYDRA_CLIENT_ID: 'editor-app') do
        example.run
      end
    end

    it 'logs out and returns to the editor host via the identity service' do
      host! 'editor.example.com'
      sign_in(build(:user))

      get '/logout'

      expect(response).to redirect_to(
        "#{RpiAuth.configuration.identity_url}/logout?returnTo=http%3A%2F%2Feditor.example.com%2F"
      )
      expect(session[:current_user]).to be_nil
    end
  end
end
