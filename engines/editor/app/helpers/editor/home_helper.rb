# frozen_string_literal: true

module Editor
  module HomeHelper
    PROJECTS_SITE_LOCALES = { 'en-US' => 'en' }.freeze

    def projects_site_pathway_url(pathway)
      locale = PROJECTS_SITE_LOCALES.fetch(current_locale, current_locale)
      "https://projects.raspberrypi.org/#{locale}/pathways/#{pathway}"
    end

    def code_classroom_login_url(user_type)
      URI.join(ENV.fetch('EDITOR_PUBLIC_URL'), "/auth/user_login/#{user_type}").to_s
    end
  end
end
