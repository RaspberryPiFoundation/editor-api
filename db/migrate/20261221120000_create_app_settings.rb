# frozen_string_literal: true

class CreateAppSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :app_settings, id: :uuid do |t|
      t.string :key, null: false
      t.string :value, null: false
      t.timestamps
    end

    add_index :app_settings, :key, unique: true
  end
end
