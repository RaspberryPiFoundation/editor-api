# frozen_string_literal: true

module Editor
  module ProjectsHelper
    PROJECT_TYPE_ILLUSTRATIONS = {
      Project::Types::PYTHON => 'editor/python-editor-illustration.svg',
      Project::Types::HTML => 'editor/web-editor-illustration.svg',
      Project::Types::CODE_EDITOR_SCRATCH => 'editor/blocks-editor-illustration.svg'
    }.freeze

    ACCESS_TOKEN_COOKIE = 'editor_access_token'
    FEEDBACK_FORM_URL = 'https://form.raspberrypi.org/f/code-editor-feedback'
    SIDEBAR_PANELS = %w[projects file images settings info].freeze

    def project_type_illustration(project)
      PROJECT_TYPE_ILLUSTRATIONS.fetch(project.project_type)
    end

    def editor_web_component_url
      WebComponentUrl.current
    end

    def editor_web_component_auth_key
      "oidc.user:#{RpiAuth.configuration.auth_url}:#{ENV.fetch('EDITOR_HYDRA_CLIENT_ID')}"
    end

    def editor_web_component_options
      {
        auth_key: editor_web_component_auth_key,
        load_remix_disabled: true,
        with_projectbar: true,
        project_name_editable: true,
        with_sidebar: true,
        sidebar_options: SIDEBAR_PANELS.to_json,
        output_split_view: true,
        react_app_api_endpoint: ENV.fetch('HOST_URL'),
        scratch_api_endpoint: ENV.fetch('HOST_URL'),
        load_cache: true,
        feedback_form_url: FEEDBACK_FORM_URL,
        offline_enabled: 'false',
        friendly_errors_enabled: feature_enabled?(:friendly_errors),
        ai_errors_enabled: feature_enabled?(:ai_friendly_errors)
      }
    end

    def editor_events_data
      return unless current_user

      {
        controller: 'events',
        events_api_url_value: ENV.fetch('HOST_URL'),
        events_auth_key_value: editor_web_component_auth_key
      }
    end

    def feature_enabled?(feature)
      FeatureFlagHelpers.enabled_for_user?(feature, current_user, current_user&.schools&.first)
    end
  end
end
