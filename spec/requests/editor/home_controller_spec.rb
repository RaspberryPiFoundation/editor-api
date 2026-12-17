# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::HomeController do
  describe 'GET /:locale' do
    around do |example|
      ClimateControl.modify(EDITOR_HOST_URL: 'https://editor.example.com', EDITOR_HYDRA_CLIENT_ID: 'editor-app') do
        example.run
      end
    end

    it 'shows the Code Editor homepage on the editor host' do
      host! 'editor.example.com'
      get '/en'
      expect(response.body).to include('<h1>Code Editor</h1>')
    end

    it 'loads the Code Editor JavaScript' do
      host! 'editor.example.com'
      get '/en'
      expect(response.body).to include('import "editor/application"')
    end

    it 'redirects / to the English homepage' do
      host! 'editor.example.com'
      get '/'
      expect(response).to redirect_to('/en')
    end

    it 'renders the page in the locale from the path' do
      host! 'editor.example.com'
      get '/fr-FR'
      expect(response.body).to include('<html lang="fr-FR">', 'locale="fr-FR"')
    end

    it 'does not serve unknown locales' do
      host! 'editor.example.com'
      get '/xx'
      expect(response).to have_http_status(:not_found)
    end

    it 'renders the global nav with log in and the footer' do
      host! 'editor.example.com'
      get '/en'
      expect(response.body).to include('<rpf-global-nav')
      expect(response.body).to include('logged-in="false"', 'log-in-path="/auth/rpi"', 'log-out-path="/logout"')
      expect(response.body).to include('Raspberry Pi Foundation UK registered charity 1129409')
    end

    it 'shows the user as logged in with their project names after logging in on the editor host' do
      user = build(:user)
      create(:project, user_id: user.id, name: 'My project')
      create(:project, name: 'Someone else\'s project')
      host! 'editor.example.com'
      sign_in(user)
      get '/en'
      expect(response.body).to include('logged-in="true"', '<li>My project</li>')
      expect(response.body).not_to include('Someone else')
    end

    it 'does not serve the Code Editor homepage on other hosts' do
      host! 'editor-api.example.com'
      get '/en'
      expect(response.body).not_to include('<h1>Code Editor</h1>')
    end

    it 'does not serve host app routes on the editor host' do
      host! 'editor.example.com'
      get '/info/release'
      expect(response).to have_http_status(:not_found)
    end
  end
end
