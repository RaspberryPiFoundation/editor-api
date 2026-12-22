# frozen_string_literal: true

module Editor
  module WebComponentUrl
    LATEST_VERSION = 'latest_version'
    SETTING_KEY = 'editor-web-component-url'

    def self.current
      AppSetting.fetch(SETTING_KEY) { ENV.fetch('EDITOR_WEB_COMPONENT_URL') }
    end

    def self.update_to_latest_release(url = ENV.fetch('EDITOR_WEB_COMPONENT_URL'))
      AppSetting.store(SETTING_KEY, resolve(url))
    end

    def self.resolve(url)
      return url unless url.end_with?(LATEST_VERSION)

      latest_version_path = Faraday.new { |connection| connection.response :raise_error }.get(url).body.strip
      raise "#{url} returned an empty release path" if latest_version_path.empty?

      url.delete_suffix(LATEST_VERSION) + latest_version_path
    end
  end
end
