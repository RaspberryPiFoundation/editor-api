# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::SessionsController do
  describe 'GET /logout' do
    it 'logs out and returns to the editor host via the identity service' do
      sign_in(build(:user))

      get '/logout'

      expect(response).to redirect_to(
        "#{RpiAuth.configuration.identity_url}/logout?returnTo=#{CGI.escape("http://#{Editor::HostConstraint.editor_host}/")}"
      )
      expect(session[:current_user]).to be_nil
    end
  end
end
