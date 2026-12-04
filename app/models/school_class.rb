# frozen_string_literal: true

class SchoolClass < ApplicationRecord
  belongs_to :school
  has_many :students, class_name: :ClassStudent, inverse_of: :school_class, dependent: :destroy
  has_many :teachers, class_name: :ClassTeacher, inverse_of: :school_class, dependent: :destroy
  has_many :lessons, dependent: :nullify
  accepts_nested_attributes_for :teachers

  scope :with_teachers, ->(user_id) { joins(:teachers).where(teachers: { id: user_id }) }

  before_validation :assign_class_code, on: %i[create import]
  before_validation :assign_join_code, on: %i[create import]

  validates :name, presence: true
  validates :code, uniqueness: { scope: :school_id }, presence: true, format: { with: /\d\d-\d\d-\d\d/, allow_nil: false }
  validates :join_code, uniqueness: true, presence: true, format: { with: JoinCodeGenerator::FORMAT_REGEX, allow_nil: false }
  validate :code_cannot_be_changed
  validate :school_class_has_at_least_one_teacher, on: %i[create import]

  enum :import_origin, { google_classroom: 0 }, validate: { allow_nil: true }

  validates :import_origin, presence: true, on: :import
  validates :import_id, presence: true, on: :import

  validates :import_id, uniqueness: { scope: %i[school_id import_origin] }, if: -> { import_id.present? }

  before_destroy { ClassTeacher.unscoped.where(school_class_id: id).delete_all }

  has_paper_trail(
    meta: {
      meta_school_id: ->(cm) { cm.school&.id }
    }
  )

  after_commit :do_salesforce_sync, on: %i[create update], if: -> { FeatureFlags.salesforce_sync? }

  def self.teachers
    teacher_ids = all.map(&:teacher_ids).flatten.uniq
    User.from_userinfo(ids: teacher_ids)
  end

  def self.with_teachers
    by_id = teachers.index_by(&:id)
    all.map { |instance| [instance, instance.teacher_ids.map { |teacher_id| by_id[teacher_id] }] }
  end

  def teacher_ids
    teachers.pluck(:teacher_id)
  end

  def with_teachers
    [self, User.from_userinfo(ids: teacher_ids)]
  end

  def assign_class_code
    return if code.present?

    5.times do
      self.code = ForEducationCodeGenerator.generate
      return if code_is_unique_within_school?
    end

    errors.add(:code, 'could not be generated')
  end

  def assign_join_code
    return if join_code.present?

    5.times do
      self.join_code = JoinCodeGenerator.generate
      return if join_code_is_unique?
    end

    errors.add(:join_code, 'could not be generated')
  end

  def regenerate_join_code!
    self.join_code = nil
    assign_join_code
    save!
  rescue ActiveRecord::RecordNotUnique
    self.join_code = nil
    assign_join_code
    save!
  end

  def submitted_projects_count
    lessons.to_a.sum(&:submitted_projects_count)
  end

  private

  def do_salesforce_sync
    Salesforce::SchoolClassSyncJob.perform_later(school_class_id: id)
  end

  def school_class_has_at_least_one_teacher
    return if teachers.present?

    errors.add(:teachers, 'must have at least one teacher')
  end

  def code_cannot_be_changed
    errors.add(:code, 'cannot be changed after verification') if code_was.present? && code_changed?
  end

  def code_is_unique_within_school?
    code.present? && SchoolClass.where(code:, school:).none?
  end

  def join_code_is_unique?
    join_code.present? && SchoolClass.where(join_code:).where.not(id:).none?
  end
end
