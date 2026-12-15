# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::ProjectsController do
  around do |example|
    ClimateControl.modify(EDITOR_HOST_URL: 'https://editor.example.com', EDITOR_HYDRA_CLIENT_ID: 'editor-app') do
      example.run
    end
  end

  let(:user) { build(:user) }

  before do
    host! 'editor.example.com'
  end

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
end
