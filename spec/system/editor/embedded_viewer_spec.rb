# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Code Editor embedded viewer', :js do
  it 'runs a public project in an iframe on another site' do
    project = create(:project, user_id: nil, locale: 'en')
    create(:default_python_component, project:, content: 'print("Hello from the embedded project")')

    visit "data:text/html,<iframe src='#{ENV.fetch('EDITOR_HOST_URL')}/en/embed/viewer/#{project.identifier}' width='600' height='600'></iframe>"

    within_frame do
      viewer = find('editor-wc:defined').shadow_root
      viewer.find('.run-bar .btn').click

      expect(viewer).to have_css('.pythonrunner-console', text: 'Hello from the embedded project')
    end
  end
end
