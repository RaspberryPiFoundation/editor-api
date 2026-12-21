# frozen_string_literal: true

RSpec.shared_context 'with requests to the Code Editor host' do
  before do
    host! Editor::HostConstraint.editor_host
  end
end
