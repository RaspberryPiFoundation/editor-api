# frozen_string_literal: true

namespace :editor do
  desc 'Update the editor web component URL to the latest release'
  task update_web_component_url_to_latest_release: :environment do
    Editor::WebComponentUrl.update_to_latest_release
  end
end
