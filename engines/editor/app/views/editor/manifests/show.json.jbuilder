# frozen_string_literal: true

json.short_name 'RPi Code Editor'
json.name 'Raspberry Pi Code Editor'
json.description 'Code editor created by the Raspberry Pi Foundation'
json.icons do
  json.child! do
    json.src image_path('editor/favicon.ico')
    json.type 'image/x-icon'
    json.sizes '64x64 32x32 24x24 16x16'
  end
  json.child! do
    json.src image_path('editor/editor_logo.svg')
    json.type 'image/svg+xml'
    json.sizes 'any'
    json.purpose 'any maskable'
  end
end
json.start_url '.'
json.display 'standalone'
json.theme_color '#ffffff'
json.background_color '#e7f8f7'
