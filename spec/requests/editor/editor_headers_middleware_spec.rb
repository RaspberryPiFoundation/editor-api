# frozen_string_literal: true

require 'rails_helper'

RSpec.describe EditorHeadersMiddleware do
  it 'isolates every response on the editor host' do
    ['/en', '/', '/missing', '/robots.txt'].each do |path|
      get path

      expect(response.headers).to include(
        'Cross-Origin-Opener-Policy' => 'same-origin',
        'Cross-Origin-Embedder-Policy' => 'require-corp'
      )
    end
  end

  it 'does not change responses on other hosts' do
    host! 'www.example.com'

    get '/'

    expect(response.headers).not_to include('Cross-Origin-Opener-Policy', 'Cross-Origin-Embedder-Policy')
  end
end
