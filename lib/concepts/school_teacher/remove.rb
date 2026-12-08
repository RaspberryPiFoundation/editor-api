# frozen_string_literal: true

module SchoolTeacher
  class Remove
    class << self
      def call(school:, teacher_id:)
        response = OperationResponse.new

        if school.roles.owner.exists?(user_id: teacher_id)
          response[:error] = 'A school owner cannot be removed as a teacher'
          return response
        end

        remove_teacher(school, teacher_id)
        response
      end

      private

      def remove_teacher(school, teacher_id)
        ActiveRecord::Base.transaction do
          role = school.roles.teacher.find_by!(user_id: teacher_id)
          role.archive!

          school.class_teachers.where(teacher_id:).find_each(&:archive!)
        end
      end
    end
  end
end
