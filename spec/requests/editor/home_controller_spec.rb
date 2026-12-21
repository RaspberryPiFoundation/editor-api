# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::HomeController do
  describe 'GET /:locale' do
    around do |example|
      ClimateControl.modify(
        EDITOR_HOST_URL: 'https://editor.example.com',
        EDITOR_HYDRA_CLIENT_ID: 'editor-app',
        EDITOR_PUBLIC_URL: 'https://classroom.example.com'
      ) do
        example.run
      end
    end

    it 'shows the Code Editor homepage on the editor host' do
      host! 'editor.example.com'
      get '/en'
      expect(response.body).to include(
        'Start coding, no setup required!',
        'href="/en/projects/blank-python-starter"',
        'href="/en/projects/blank-html-starter"'
      )
    end

    it 'links to the Projects site pathways in the matching locale' do
      host! 'editor.example.com'
      get '/en-US'
      expect(response.body).to include(
        'href="https://projects.raspberrypi.org/en/pathways/python-intro"',
        'href="https://projects.raspberrypi.org/en/pathways/web-intro"'
      )
    end

    it 'lets logged out users log in to the Code Editor or Code Classroom' do
      host! 'editor.example.com'
      get '/fr-FR'
      expect(response.body).to include(
        'action="/auth/rpi"',
        'name="returnTo" value="/fr-FR/projects"',
        'href="https://classroom.example.com/auth/user_login/student"',
        'href="https://classroom.example.com/auth/user_login/full"'
      )
    end

    it 'does not show logged in users how to log in' do
      host! 'editor.example.com'
      sign_in(build(:user))
      get '/en'
      expect(response.body).not_to include('Ready to continue?')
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

    it 'keeps the query string when redirecting / to the English homepage' do
      host! 'editor.example.com'
      get '/?project=abc&page=2'
      expect(response).to redirect_to('http://editor.example.com/en?page=2&project=abc')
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

    it 'shows the user as logged in after logging in on the editor host' do
      host! 'editor.example.com'
      sign_in(build(:user))
      get '/en'
      expect(response.body).to include('logged-in="true"')
    end

    it 'does not serve the Code Editor homepage on other hosts' do
      host! 'editor-api.example.com'
      get '/en'
      expect(response.body).not_to include('Start coding, no setup required!')
    end

    it 'does not serve host app routes on the editor host' do
      host! 'editor.example.com'
      get '/info/release'
      expect(response).to have_http_status(:not_found)
    end
  end
end
