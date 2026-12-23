# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Editor::EmbeddedViewerController do
  describe 'GET /:locale/embed/viewer/:identifier' do
    it 'shows only the output of a public project, in any locale' do
      create(:project, identifier: 'public-project', user_id: nil, locale: 'en')

      get '/de-DE/embed/viewer/public-project'

      expect(response.body).to include(
        '<editor-wc class="c-editor__wc" identifier="public-project" locale="de-DE"',
        'embedded="true" output_only="true"',
        "src=\"#{ENV.fetch('EDITOR_WEB_COMPONENT_URL')}/web-component.js\""
      )
      expect(response.body).not_to include('rpf-global-nav', 'class="footer"', 'auth_key')
    end

    it 'can be embedded in other sites' do
      create(:project, identifier: 'public-project', user_id: nil, locale: 'en')

      get '/en/embed/viewer/public-project'

      expect(response.headers).to include('Cross-Origin-Resource-Policy' => 'cross-origin')
      expect(response.headers).not_to include('X-Frame-Options')
    end

    it 'returns not found for private projects, even for their owner' do
      user = build(:user)
      create(:project, identifier: 'my-project', user_id: user.id, locale: 'en')
      sign_in(user)

      get '/en/embed/viewer/my-project'

      expect(response).to have_http_status(:not_found)
    end
  end
end
