# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Code Editor project list', :js do
  let(:user) { build(:user) }

  before do
    stub_sign_in(user)
  end

  it 'loads more projects' do
    stub_const('Editor::ProjectsController::PAGE_SIZE', 1)
    create(:project, user_id: user.id, name: 'Oldest project', updated_at: 1.day.ago)
    create(:project, user_id: user.id)

    visit "#{ENV.fetch('EDITOR_HOST_URL')}/en/projects"
    expect(page).to have_css('.editor-project-list__item', count: 1)
    click_on 'Load more projects'

    expect(page).to have_text('newest project')
    expect(page).to have_no_text('Load more projects')
  end

  it 'renames a project' do
    create(:project, user_id: user.id, name: 'Old name')

    visit "#{ENV.fetch('EDITOR_HOST_URL')}/en/projects"
    click_on 'Rename project'
    fill_in 'Change the name of your project', with: 'New name'
    click_on 'Save'

    expect(page).to have_text('You have renamed your project.')
    expect(page).to have_text('New name')
  end

  it 'deletes a project' do
    create(:project, user_id: user.id, name: 'Unwanted project')

    visit "#{ENV.fetch('EDITOR_HOST_URL')}/en/projects"
    click_on 'Delete project'
    within('dialog[open]') { click_on 'Delete' }

    expect(page).to have_text('No projects created yet')
    expect(page).to have_no_text('Unwanted project')
  end
end
