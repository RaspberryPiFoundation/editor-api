# frozen_string_literal: true

module Editor
  class HostConstraint
    def self.matches?(request)
      request.host == editor_host
    end

    def self.editor_host
      URI.parse(ENV.fetch('EDITOR_HOST_URL', '')).host
    end
  end
end
