# frozen_string_literal: true

require 'rpi_auth/spec_helpers'

module SignInStubs
  include RpiAuth::SpecHelpers

  # rubocop:disable-next RSpec/AnyInstance
  def stub_sign_in(user)
    allow_any_instance_of(RpiAuth::Controllers::CurrentUser).to receive(:current_user).and_return(user)
  end

  def sign_in(user)
    stub_auth_for(user:, id_param: :id)
    post rpi_auth_login_path
    follow_redirect!
  end
end
