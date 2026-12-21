# frozen_string_literal: true

module Editor
  module HomeHelper
    PROJECTS_SITE_LOCALES = { 'en-US' => 'en' }.freeze

    def projects_site_pathway_url(pathway)
      locale = PROJECTS_SITE_LOCALES.fetch(current_locale, current_locale)
      "https://projects.raspberrypi.org/#{locale}/pathways/#{pathway}"
    end
  end
end
