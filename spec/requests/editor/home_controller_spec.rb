# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::HomeController do
  describe 'GET /' do
    around do |example|
      ClimateControl.modify(EDITOR_HOST_URL: 'https://editor.example.com', EDITOR_HYDRA_CLIENT_ID: 'editor-app') do
        example.run
      end
    end

    it 'shows the Code Editor homepage on the editor host' do
      host! 'editor.example.com'
      get '/'
      expect(response.body).to include('<h1>Code Editor</h1>')
    end

    it 'renders the global nav with log in and the footer' do
      host! 'editor.example.com'
      get '/'
      expect(response.body).to include('<rpf-global-nav')
      expect(response.body).to include('logged-in="false"', 'log-in-path="/auth/rpi"', 'log-out-path="/logout"')
      expect(response.body).to include('Raspberry Pi Foundation UK registered charity 1129409')
    end

    it 'shows the user as logged in after logging in on the editor host' do
      host! 'editor.example.com'
      sign_in(build(:user))
      get '/'
      expect(response.body).to include('logged-in="true"')
    end

    it 'does not serve the Code Editor homepage on other hosts' do
      host! 'editor-api.example.com'
      get '/'
      expect(response.body).not_to include('<h1>Code Editor</h1>')
    end

    it 'does not serve host app routes on the editor host' do
      host! 'editor.example.com'
      get '/info/release'
      expect(response).to have_http_status(:not_found)
    end
  end
end
