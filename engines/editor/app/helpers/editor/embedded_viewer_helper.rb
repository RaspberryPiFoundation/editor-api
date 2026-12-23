# frozen_string_literal: true

module Editor
  module EmbeddedViewerHelper
    def embedded_web_component_options
      {
        load_remix_disabled: true,
        embedded: true,
        output_only: true,
        output_split_view: true,
        react_app_api_endpoint: ENV.fetch('HOST_URL'),
        scratch_api_endpoint: ENV.fetch('HOST_URL')
      }
    end
  end
end
