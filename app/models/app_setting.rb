# frozen_string_literal: true

class AppSetting < ApplicationRecord
  validates :key, presence: true, uniqueness: true
  validates :value, presence: true

  def self.fetch(key, &)
    find_by(key:)&.value || yield
  end

  def self.store(key, value)
    find_or_initialize_by(key:).update!(value:)
  end
end
