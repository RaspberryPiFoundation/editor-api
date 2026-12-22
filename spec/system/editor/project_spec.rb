# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Code Editor project page', :js do
  let(:user) { build(:user, token: UserProfileMock::TOKEN) }

  it 'shows a public project and saves changes to it as a remix' do
    project = create(:project, name: 'Public project', user_id: nil, locale: 'en')
    create(:default_python_component, project:, content: 'print("Hello from the public project")')
    stub_sign_in(user)
    authenticated_in_hydra_as(user)

    visit "#{ENV.fetch('EDITOR_HOST_URL')}/en/projects/#{project.identifier}"

    expect(editor).to have_css('.cm-content', text: 'Hello from the public project')

    editor.find('.cm-content').send_keys(' # My change')
    editor.find('button[aria-label="Save"]').click

    expect(page).to have_no_current_path("/en/projects/#{project.identifier}")
    page.refresh

    expect(editor).to have_css('.cm-content', text: 'print("Hello from the public project") # My change')
  end

  def editor
    find('editor-wc:defined').shadow_root
  end
end
