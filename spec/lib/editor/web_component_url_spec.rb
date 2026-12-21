# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::WebComponentUrl do
  let(:latest_version_url) { 'https://editor-static.example.com/releases/latest_version' }

  describe '.current' do
    it 'uses the URL stored by the last release' do
      AppSetting.store('editor-web-component-url', 'https://editor-static.example.com/releases/v1.2.3')

      expect(described_class.current).to eq('https://editor-static.example.com/releases/v1.2.3')
    end

    it 'uses EDITOR_WEB_COMPONENT_URL when no URL has been stored' do
      expect(described_class.current).to eq(ENV.fetch('EDITOR_WEB_COMPONENT_URL'))
    end
  end

  describe '.update_to_latest_release' do
    it 'stores the URL of the latest release' do
      AppSetting.store('editor-web-component-url', 'https://editor-static.example.com/releases/v1.2.2')
      stub_request(:get, latest_version_url).to_return(body: "v1.2.3\n")

      described_class.update_to_latest_release(latest_version_url)

      expect(described_class.current).to eq('https://editor-static.example.com/releases/v1.2.3')
    end
  end

  describe '.resolve' do
    it 'uses other URLs as they are' do
      expect(described_class.resolve('http://localhost:3011')).to eq('http://localhost:3011')
    end

    it 'raises when the latest release cannot be found' do
      stub_request(:get, latest_version_url).to_return(status: 404)

      expect { described_class.resolve(latest_version_url) }.to raise_error(Faraday::ResourceNotFound)
    end

    it 'raises when the latest release is empty' do
      stub_request(:get, latest_version_url).to_return(body: '')

      expect { described_class.resolve(latest_version_url) }.to raise_error(/empty release path/)
    end
  end
end
