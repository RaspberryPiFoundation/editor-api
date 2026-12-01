# frozen_string_literal: true

module SchoolTeacher
  class Remove
    class << self
      def call(school:, teacher_id:)
        response = OperationResponse.new
        remove_teacher(school, teacher_id)
        response
      rescue ActiveRecord::RecordNotFound
        raise
      rescue StandardError => e
        Sentry.capture_exception(e)
        response[:error] = "Error removing school teacher: #{e}"
        response
      end

      private

      def remove_teacher(school, teacher_id)
        ActiveRecord::Base.transaction do
          role = school.roles.teacher.find_by!(user_id: teacher_id)
          role.archive!

          ClassTeacher.joins(:school_class)
                      .where(teacher_id:, school_classes: { school_id: school.id })
                      .find_each(&:archive!)
        end
      end
    end
  end
end
