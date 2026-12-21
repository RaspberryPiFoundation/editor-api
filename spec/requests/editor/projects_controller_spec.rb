# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::ProjectsController do
  let(:user) { build(:user) }

  describe 'GET /:locale/projects' do
    it "lists the user's personal projects" do
      create(:project, user_id: user.id, name: 'My project', project_type: Project::Types::HTML)
      create(:project, name: "Someone else's project")
      create(:project, user_id: user.id, name: 'Lesson project', lesson: create(:lesson))
      sign_in(user)

      get '/en/projects'

      expect(response.body).to include('Your projects', 'My project', 'Web', 'Edited', 'Open project menu')
      expect(response.body).not_to include("Someone else's project", 'Lesson project')
    end

    it 'shows a message when the user has no projects' do
      sign_in(user)

      get '/en/projects'

      expect(response.body).to include('No projects created yet')
    end

    it 'redirects logged out users to the homepage' do
      get '/en/projects'

      expect(response).to redirect_to('/en')
    end
  end

  describe 'GET /:locale/projects/:identifier' do
    it 'shows the project in the editor web component' do
      create(:project, identifier: 'blank-python-starter', user_id: nil, locale: 'en')

      get '/fr-FR/projects/blank-python-starter'

      expect(response.body).to include(
        '<editor-wc class="c-editor__wc" identifier="blank-python-starter" locale="fr-FR"',
        "src=\"#{ENV.fetch('EDITOR_WEB_COMPONENT_URL')}/web-component.js\""
      )
    end

    it "shows the user's own projects" do
      create(:project, identifier: 'my-project', user_id: user.id, locale: 'en')
      sign_in(user)

      get '/en/projects/my-project'

      expect(response).to have_http_status(:ok)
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
end
