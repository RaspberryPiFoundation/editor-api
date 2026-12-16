# frozen_string_literal: true

class Lesson
  class Update
    class << self
      def call(lesson:, lesson_params:)
        response = OperationResponse.new
        response[:lesson] = lesson

        begin
          ActiveRecord::Base.transaction do
            lesson.assign_attributes(lesson_params)
            lesson.save!
            rename_lesson_projects(lesson) if lesson_params[:name].present?
          end
        rescue StandardError => e
          Sentry.capture_exception(e)
          response[:error] = "Error updating lesson: #{error_details(lesson, e)}"
          lesson.restore_attributes
        end

        response
      end

      private

      def rename_lesson_projects(lesson)
        return unless lesson.project

        rename_project(lesson.project, lesson.name)
        Project.where(remixed_from_id: lesson.project.id).find_each do |remix|
          rename_project(remix, lesson.name)
        end
      end

      def rename_project(project, name)
        project.update!(name:) unless project.name == name
      end

      def error_details(lesson, error)
        record = error.is_a?(ActiveRecord::RecordInvalid) ? error.record : nil
        record_messages = record&.errors&.full_messages
        if record_messages.present?
          prefix = record.equal?(lesson) ? '' : "#{record.model_name.human}: "
          return "#{prefix}#{record_messages.join(', ')}"
        end

        lesson.errors.full_messages.join(', ').presence || 'an unexpected error occurred'
      end
    end
  end
end
