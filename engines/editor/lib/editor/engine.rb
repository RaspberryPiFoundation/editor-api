# frozen_string_literal: true

module Editor
  class Engine < ::Rails::Engine
    isolate_namespace Editor

    initializer 'editor.importmap', before: 'importmap' do |app|
      app.config.importmap.paths << root.join('config/importmap.rb')
      app.config.importmap.cache_sweepers << root.join('app/javascript')
    end

    initializer 'editor.assets' do |app|
      app.config.assets.paths << root.join('app/javascript')
    end
  end
end
