# frozen_string_literal: true

module Editor
  class NonEditorHostConstraint
    def self.matches?(request)
      !HostConstraint.matches?(request)
    end
  end
end
