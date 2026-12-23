# frozen_string_literal: true

class EditorHeadersMiddleware
  HEADERS = {
    'Cross-Origin-Opener-Policy' => 'same-origin',
    'Cross-Origin-Embedder-Policy' => 'require-corp'
  }.freeze

  def initialize(app)
    @app = app
  end

  def call(env)
    status, headers, response = @app.call(env)
    headers.merge!(HEADERS) if Editor::HostConstraint.matches?(ActionDispatch::Request.new(env))

    [status, headers, response]
  end
end
