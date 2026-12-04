# frozen_string_literal: true

class ClassTeacher < ApplicationRecord
  belongs_to :school_class
  delegate :school, to: :school_class
  attr_accessor :teacher

  validates :teacher_id, presence: true, uniqueness: {
    scope: :school_class_id,
    case_sensitive: false
  }

  validate :teacher_has_the_school_teacher_role_for_the_school

  default_scope { where(archived_at: nil) }

  has_paper_trail(
    meta: {
      meta_school_id: ->(cm) { cm.school_class&.school_id }
    }
  )

  # Re-sync the parent SchoolClass when a teacher is added or removed. The ClassTeacher itself
  # syncs on :create and :update (archiving/restoring sets archived_at); a destroyed record has nothing to publish.
  after_commit :enqueue_school_class_sync, on: %i[create destroy], if: -> { FeatureFlags.salesforce_sync? }
  after_commit :enqueue_class_teacher_sync, on: %i[create update], if: -> { FeatureFlags.salesforce_sync? }

  def user_id
    teacher_id
  end

  def archive!
    update!(archived_at: Time.zone.now)
  end

  private

  def enqueue_school_class_sync
    Salesforce::SchoolClassSyncJob.perform_later(school_class_id: school_class_id)
  end

  def enqueue_class_teacher_sync
    Salesforce::ClassTeacherSyncJob.perform_later(class_teacher_id: id)
  end

  def teacher_has_the_school_teacher_role_for_the_school
    return unless (teacher_id_changed? || archived_at_changed?(to: nil)) && errors.blank? && teacher.present?

    return if teacher.school_teacher?(school)

    msg = "'#{teacher.id}' does not have the 'school-teacher' role for organisation '#{school.id}'"
    errors.add(:teacher, msg)
  end
end
