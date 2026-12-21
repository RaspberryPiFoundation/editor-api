# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::ManifestsController do
  describe 'GET /manifest.json' do
    it 'returns the web app manifest with the editor icons' do
      get '/manifest.json'
      expect(response.parsed_body['name']).to eq('Raspberry Pi Code Editor')
      expect(response.parsed_body['icons'].pluck('src')).to all(include('/assets/editor/'))
    end
  end
end
