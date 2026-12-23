# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::ProjectsController do
  let(:user) { build(:user) }

  describe 'GET /:locale/projects' do
    it "lists the user's personal projects" do
      create(:project, user_id: user.id, name: 'My project', identifier: 'my-project', project_type: Project::Types::HTML)
      create(:project, name: "Someone else's project")
      create(:project, user_id: user.id, name: 'Lesson project', lesson: create(:lesson))
      sign_in(user)

      get '/en/projects'

      expect(response.body).to include('Your projects', 'My project', 'Web', 'Edited')
      expect(response.body).to include('href="/en/projects/my-project"')
      expect(response.body).not_to include("Someone else's project", 'Lesson project')
    end

    it 'shows a message when the user has no projects' do
      sign_in(user)

      get '/en/projects'

      expect(response.body).to include('No projects created yet')
    end

    it 'shows a page of the most recently edited projects with a link to load more' do
      stub_const('Editor::ProjectsController::PAGE_SIZE', 1)
      create(:project, user_id: user.id, name: 'Oldest project', updated_at: 1.day.ago)
      create(:project, user_id: user.id)
      sign_in(user)

      get '/en/projects'

      expect(response.body).to include('href="/en/projects?page=2"')
      expect(response.body).not_to include('Oldest project')
    end

    it 'appends the next page of projects with a Turbo Stream' do
      stub_const('Editor::ProjectsController::PAGE_SIZE', 1)
      create(:project, user_id: user.id, name: 'Oldest project', updated_at: 1.day.ago)
      create(:project, user_id: user.id)
      sign_in(user)

      get '/en/projects', params: { page: 2 }, headers: { Accept: 'text/vnd.turbo-stream.html' }

      expect(response.body).to include('<turbo-stream action="append" target="projects">', 'Oldest project')
      expect(response.body).not_to include('page=3')
    end

    it 'redirects logged out users to the homepage' do
      get '/en/projects'

      expect(response).to redirect_to('/en')
    end
  end

  describe 'GET /:locale/projects/:identifier' do
    let(:auth_key) { "oidc.user:#{RpiAuth.configuration.auth_url}:#{ENV.fetch('EDITOR_HYDRA_CLIENT_ID')}" }

    it 'shows the project in the editor web component' do
      create(:project, identifier: 'blank-python-starter', user_id: nil, locale: 'en')

      get '/fr-FR/projects/blank-python-starter'

      expect(response.body).to include(
        '<editor-wc class="c-editor__wc" data-project-target="editor" identifier="blank-python-starter" locale="fr-FR"',
        'data-controller="project" data-project-projects-path-value="/fr-FR/projects"',
        'click@document->project#followLink',
        "src=\"#{ENV.fetch('EDITOR_WEB_COMPONENT_URL')}/web-component.js\""
      )
    end

    it "hands the user's access token to the page in a short-lived cookie" do
      create(:project, identifier: 'my-project', user_id: user.id, locale: 'en')
      sign_in(user)

      get '/en/projects/my-project'

      token_cookie = Array(response.headers['Set-Cookie']).join("\n")[/^editor_access_token=.*$/]
      access_token = CGI.unescape(token_cookie[/\Aeditor_access_token=([^;]+)/, 1])
      expect(token_cookie).to include('path=/en/projects/my-project', 'expires=', 'samesite=strict')
      expect(response.body).not_to include(access_token)
      expect(response.body).to include("auth_key=\"#{auth_key}\"", "const userId = \"#{user.id}\";")
      expect(response.body).not_to include("action=\"#{rpi_auth_login_path}\"")
      expect(response.body).to include('data-controller="events"')
    end

    it 'lets logged out users log in from the web component' do
      create(:project, identifier: 'blank-python-starter', user_id: nil, locale: 'en')

      get '/en/projects/blank-python-starter'

      expect(response.body).to include(
        'const userId = null;',
        'editor-logIn@document->project#logIn',
        "action=\"#{rpi_auth_login_path}\""
      )
      expect(response.body).not_to include('data-controller="events"')
    end

    it 'turns on the features enabled for the user' do
      create(:project, identifier: 'blank-python-starter', user_id: nil, locale: 'en')
      Flipper.enable(:friendly_errors)

      get '/en/projects/blank-python-starter'

      expect(response.body).to include('friendly_errors_enabled="true"', 'ai_errors_enabled="false"')
    end

    it "uses the user's saved editor theme" do
      create(:project, identifier: 'blank-python-starter', user_id: nil, locale: 'en')
      cookies[:theme] = 'dark'

      get '/en/projects/blank-python-starter'

      expect(response.body).to include(
        '<div id="app" class="--dark app--editor" data-controller="theme" data-theme-saved-value="dark"',
        'theme="dark"'
      )
    end

    it "returns not found for projects the user can't see" do
      create(:project, identifier: 'someone-elses-project', locale: 'en')
      sign_in(user)

      get '/en/projects/someone-elses-project'

      expect(response).to have_http_status(:not_found)
    end

    it "returns not found for projects that don't exist" do
      get '/en/projects/missing-project'

      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'PATCH /:locale/projects/:id' do
    it 'renames the project and shows a message' do
      project = create(:project, user_id: user.id, name: 'Old name')
      sign_in(user)

      patch "/en/projects/#{project.id}", params: { project: { name: 'New name' } }

      expect(project.reload.name).to eq('New name')
      follow_redirect!
      expect(response.body).to include('You have renamed your project.')
    end

    it "does not rename someone else's project" do
      project = create(:project, name: 'Old name')
      sign_in(user)

      patch "/en/projects/#{project.id}", params: { project: { name: 'New name' } }

      expect(response).to have_http_status(:not_found)
      expect(project.reload.name).to eq('Old name')
    end
  end

  describe 'DELETE /:locale/projects/:id' do
    it 'deletes the project' do
      project = create(:project, user_id: user.id)
      sign_in(user)

      delete "/en/projects/#{project.id}"

      expect(Project.exists?(project.id)).to be(false)
      expect(response).to redirect_to('/en/projects')
    end

    it "does not delete someone else's project" do
      project = create(:project)
      sign_in(user)

      delete "/en/projects/#{project.id}"

      expect(response).to have_http_status(:not_found)
      expect(Project.exists?(project.id)).to be(true)
    end
  end
end
