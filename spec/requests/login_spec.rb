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
end
