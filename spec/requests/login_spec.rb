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

  context 'when on the Code Editor host', :editor_host do
    it 'returns users to the page they logged in from' do
      stub_auth_for(user: create(:user), id_param: :id)
      post rpi_auth_login_path, params: { returnTo: '/en/projects' }
      follow_redirect!

      expect(response).to redirect_to('/en/projects')
    end

    it 'does not return users to other sites' do
      stub_auth_for(user: create(:user), id_param: :id)
      post rpi_auth_login_path, params: { returnTo: 'https://evil.example.com/' }
      follow_redirect!

      expect(response).to redirect_to('/')
    end
  end
end
