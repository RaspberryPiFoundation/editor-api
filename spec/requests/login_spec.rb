# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Logging in' do
  it 'redirects admins to the admin dashboard' do
    sign_in(create(:admin_user))

    expect(response).to redirect_to(admin_root_path)
  end

  it 'redirects other users to the home page' do
    sign_in(create(:user))

    expect(response).to redirect_to(root_path)
  end

  it 'returns users on the Code Editor host to the page they logged in from' do
    ClimateControl.modify(EDITOR_HOST_URL: 'https://editor.example.com', EDITOR_HYDRA_CLIENT_ID: 'editor-app') do
      host! 'editor.example.com'
      stub_auth_for(user: create(:user), id_param: :id)
      post rpi_auth_login_path, params: { returnTo: '/en/projects' }
      follow_redirect!

      expect(response).to redirect_to('/en/projects')
    end
  end

  it 'does not return users on the Code Editor host to other sites' do
    ClimateControl.modify(EDITOR_HOST_URL: 'https://editor.example.com', EDITOR_HYDRA_CLIENT_ID: 'editor-app') do
      host! 'editor.example.com'
      stub_auth_for(user: create(:user), id_param: :id)
      post rpi_auth_login_path, params: { returnTo: 'https://evil.example.com/' }
      follow_redirect!

      expect(response).to redirect_to('/')
    end
  end
end
