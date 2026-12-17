# frozen_string_literal: true

pin 'editor/application'
pin_all_from Editor::Engine.root.join('app/javascript/editor/controllers'), under: 'editor/controllers'
