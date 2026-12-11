# frozen_string_literal: true

module Editor
  class SessionsController < ApplicationController
    def destroy
      reset_session

      return redirect_to root_path if RpiAuth.configuration.bypass_auth

      redirect_to "#{RpiAuth.configuration.identity_url}/logout?#{{ returnTo: root_url }.to_query}",
                  allow_other_host: true
    end
  end
end
