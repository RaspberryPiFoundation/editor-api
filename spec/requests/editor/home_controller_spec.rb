# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::HomeController do
  describe 'GET /:locale' do
    it 'shows the Code Editor homepage on the editor host' do
      get '/en'
      expect(response.body).to include(
        'Start coding, no setup required!',
        'href="/en/projects/blank-python-starter"',
        'href="/en/projects/blank-html-starter"'
      )
    end

    it 'links to the Projects site pathways in the matching locale' do
      get '/en-US'
      expect(response.body).to include(
        'href="https://projects.raspberrypi.org/en/pathways/python-intro"',
        'href="https://projects.raspberrypi.org/en/pathways/web-intro"'
      )
    end

    it 'lets logged out users log in to the Code Editor or Code Classroom' do
      get '/fr-FR'
      expect(response.body).to include(
        'action="/auth/rpi"',
        'name="returnTo" value="/fr-FR/projects"',
        %(href="#{ENV.fetch('EDITOR_PUBLIC_URL')}/auth/user_login/student"),
        %(href="#{ENV.fetch('EDITOR_PUBLIC_URL')}/auth/user_login/full")
      )
    end

    it 'links logged out users to the homepage and Code Classroom' do
      get '/fr-FR'
      expect(response.body).to include('href="/fr-FR"', %(href="#{ENV.fetch('EDITOR_PUBLIC_URL')}/fr-FR"))
      expect(response.body).not_to include('Your Projects')
    end

    it 'links logged in users to their projects' do
      sign_in(build(:user))
      get '/en'
      expect(response.body).to include('href="/en/projects"', 'Your Projects')
      expect(response.body).not_to include('Your School')
    end

    %i[teacher_role owner_role].each do |role|
      it "links a user with a #{role} to their school" do
        user = build(:user)
        create(role, user_id: user.id)
        sign_in(user)
        get '/en'
        expect(response.body).to include(%(href="#{ENV.fetch('EDITOR_PUBLIC_URL')}/en/school"), 'Your School')
      end
    end

    it 'does not show logged in users how to log in' do
      sign_in(build(:user))
      get '/en'
      expect(response.body).not_to include('Ready to continue?')
    end

    it 'loads the Code Editor JavaScript' do
      get '/en'
      expect(response.body).to include('import "editor/application"')
    end

    it 'redirects / to the English homepage' do
      get '/'
      expect(response).to redirect_to('/en')
    end

    it 'keeps the query string when redirecting / to the English homepage' do
      get '/?project=abc&page=2'
      expect(response).to redirect_to("http://#{Editor::HostConstraint.editor_host}/en?page=2&project=abc")
    end

    it 'renders the page in the locale from the path' do
      get '/fr-FR'
      expect(response.body).to include('<html lang="fr-FR">', 'locale="fr-FR"')
    end

    it 'does not serve unknown locales' do
      get '/xx'
      expect(response).to have_http_status(:not_found)
    end

    it 'renders the global nav with log in, sign up and the footer' do
      get '/en'
      expect(response.body).to include('<rpf-global-nav')
      expect(response.body).to include('logged-in="false"', 'log-in-path="/auth/rpi"',
                                       'sign-up-path="/auth/rpi?login_options=force_signup"', 'log-out-path="/logout"')
      expect(response.body).to include('Raspberry Pi Foundation UK registered charity 1129409')
    end

    it 'shows the user as logged in after logging in on the editor host' do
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
      get '/info/release'
      expect(response).to have_http_status(:not_found)
    end
  end
end
