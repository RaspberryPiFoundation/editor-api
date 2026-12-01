# frozen_string_literal: true

class StudentRoleService
  class << self
    def ensure_student_role(user)
      return unless user.student_account_type? && user.school_id.present?

      school = School.find(user.school_id)
      return if user.school_student?(school)

      Role.create_student_with_tracking!(school:, student_id: user.id, creator_id: user.id)
    end
  end
end
