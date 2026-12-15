# frozen_string_literal: true

module Editor
  module ProjectsHelper
    PROJECT_TYPE_ILLUSTRATIONS = {
      Project::Types::PYTHON => 'editor/python-editor-illustration.svg',
      Project::Types::HTML => 'editor/web-editor-illustration.svg',
      Project::Types::CODE_EDITOR_SCRATCH => 'editor/blocks-editor-illustration.svg'
    }.freeze

    def project_type_illustration(project)
      PROJECT_TYPE_ILLUSTRATIONS.fetch(project.project_type)
    end
  end
end
