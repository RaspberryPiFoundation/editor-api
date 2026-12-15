# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Lesson::Update, type: :unit do
  let(:school) { create(:school) }
  let(:teacher) { create(:teacher, school:) }
  let(:student) { create(:student, school:) }
  let(:lesson) { create(:lesson, name: 'Test Lesson', user_id: teacher.id) }
  let!(:student_project) { create(:project, remixed_from_id: lesson.project.id, user_id: student.id) }

  let(:lesson_params) do
    { name: 'New Name' }
  end

  it 'returns a successful operation response' do
    response = described_class.call(lesson:, lesson_params:)
    expect(response.success?).to be(true)
  end

  it 'updates the lesson' do
    response = described_class.call(lesson:, lesson_params:)
    expect(response[:lesson].name).to eq('New Name')
  end

  it 'updates the project name' do
    described_class.call(lesson:, lesson_params:)
    expect(lesson.project.name).to eq('New Name')
  end

  it 'updates the student project name' do
    described_class.call(lesson:, lesson_params:)
    expect(student_project.reload.name).to eq('New Name')
  end

  it 'returns the lesson in the operation response' do
    response = described_class.call(lesson:, lesson_params:)
    expect(response[:lesson]).to be_a(Lesson)
  end

  context 'when updating fails' do
    let(:lesson_params) { { name: ' ' } }

    before do
      allow(Sentry).to receive(:capture_exception)
    end

    it 'does not update the lesson' do
      response = described_class.call(lesson:, lesson_params:)
      expect(response[:lesson].reload.name).to eq('Test Lesson')
    end

    it 'returns a failed operation response' do
      response = described_class.call(lesson:, lesson_params:)
      expect(response.failure?).to be(true)
    end

    it 'returns the error message in the operation response' do
      response = described_class.call(lesson:, lesson_params:)
      expect(response[:error]).to eq("Error updating lesson: Name can't be blank")
    end

    it 'does not rename the project' do
      described_class.call(lesson:, lesson_params:)
      expect(lesson.project.reload.name).to eq('Test Lesson')
    end

    it 'returns the lesson without the attempted changes' do
      response = described_class.call(lesson:, lesson_params:)
      expect(response[:lesson]).to have_attributes(name: 'Test Lesson', changed?: false)
    end

    it 'sent the exception to Sentry' do
      described_class.call(lesson:, lesson_params:)
      expect(Sentry).to have_received(:capture_exception).with(kind_of(StandardError))
    end
  end

  context 'when only the visibility changes' do
    let!(:student_project) { create(:project, name: 'Test Lesson', remixed_from_id: lesson.project.id, user_id: student.id) }
    let(:lesson_params) { { name: 'Test Lesson', visibility: 'students' } }

    it 'updates the visibility' do
      described_class.call(lesson:, lesson_params:)
      expect(lesson.reload.visibility).to eq('students')
    end

    it 'does not save the starter project or the student copies' do
      projects = [lesson.project, student_project]

      expect { described_class.call(lesson:, lesson_params:) }
        .not_to(change { projects.map { |project| project.reload.updated_at } })
    end
  end

  context 'when the lesson creator has been removed from the school' do
    let(:co_teacher) { create(:teacher, school:) }
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id, co_teacher.id]) }
    let(:lesson) { create(:lesson, school_class:, name: 'Test Lesson', user_id: teacher.id) }
    let!(:student_project) { create(:project, school:, remixed_from_id: lesson.project.id, user_id: student.id) }

    before do
      lesson.project.update!(school:)
      create(:class_student, school_class:, student_id: student.id)
      SchoolTeacher::Remove.call(school:, teacher_id: teacher.id)
      lesson.reload
    end

    it 'returns a successful operation response' do
      response = described_class.call(lesson:, lesson_params:)
      expect(response.success?).to be(true)
    end

    it 'renames the lesson' do
      described_class.call(lesson:, lesson_params:)
      expect(lesson.reload.name).to eq('New Name')
    end

    it 'renames the starter project' do
      described_class.call(lesson:, lesson_params:)
      expect(lesson.project.reload.name).to eq('New Name')
    end

    it 'renames the student copies' do
      described_class.call(lesson:, lesson_params:)
      expect(student_project.reload.name).to eq('New Name')
    end

    it 'hides the lesson when the whole lesson is sent' do
      response = described_class.call(lesson:, lesson_params: { name: 'Test Lesson', visibility: 'teachers' })
      expect(response.success?).to be(true)
    end

    it 'shows the lesson to students when the whole lesson is sent' do
      described_class.call(lesson:, lesson_params: { name: 'Test Lesson', visibility: 'students' })
      expect(lesson.reload.visibility).to eq('students')
    end
  end

  context 'when renaming a student copy fails' do
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id]) }
    let(:lesson) { create(:lesson, school_class:, name: 'Test Lesson', visibility: 'teachers', user_id: teacher.id) }
    let!(:other_student_project) { create(:project, remixed_from_id: lesson.project.id, user_id: SecureRandom.uuid) }
    let(:lesson_params) { { name: 'New Name', visibility: 'students' } }

    around do |example|
      ClimateControl.modify(SALESFORCE_ENABLED: 'true') { example.run }
    end

    before do
      student_project.update_column(:project_type, 'invalid') # rubocop:disable Rails/SkipsModelValidations
      allow(Sentry).to receive(:capture_exception)
      lesson.reload
    end

    it 'returns a failed operation response' do
      response = described_class.call(lesson:, lesson_params:)
      expect(response.failure?).to be(true)
    end

    it "returns the failing record's error" do
      response = described_class.call(lesson:, lesson_params:)
      expect(response[:error]).to eq('Error updating lesson: Project: Project type is not included in the list')
    end

    it 'does not rename the lesson' do
      described_class.call(lesson:, lesson_params:)
      expect(lesson.reload.name).to eq('Test Lesson')
    end

    it 'does not change the visibility' do
      described_class.call(lesson:, lesson_params:)
      expect(lesson.reload.visibility).to eq('teachers')
    end

    it 'returns the lesson without the attempted changes' do
      response = described_class.call(lesson:, lesson_params:)
      expect(response[:lesson]).to have_attributes(name: 'Test Lesson', visibility: 'teachers', changed?: false)
    end

    it 'does not rename the starter project' do
      described_class.call(lesson:, lesson_params:)
      expect(lesson.project.reload.name).to eq('Test Lesson')
    end

    it 'does not rename the other student copies' do
      described_class.call(lesson:, lesson_params:)
      expect(other_student_project.reload.name).not_to eq('New Name')
    end

    it 'does not enqueue Salesforce::LessonSyncJob' do
      expect { described_class.call(lesson:, lesson_params:) }
        .not_to have_enqueued_job(Salesforce::LessonSyncJob)
    end

    it 'reports the exception to Sentry' do
      described_class.call(lesson:, lesson_params:)
      expect(Sentry).to have_received(:capture_exception).with(kind_of(ActiveRecord::RecordInvalid))
    end
  end

  context 'when an unexpected error occurs' do
    before do
      allow(Project).to receive(:where).and_call_original
      allow(Project).to receive(:where).with(remixed_from_id: lesson.project.id)
                                       .and_raise(ActiveRecord::StatementInvalid, 'PG::Error: secret details')
      allow(Sentry).to receive(:capture_exception)
    end

    it 'does not rename the lesson' do
      described_class.call(lesson:, lesson_params:)
      expect(lesson.reload.name).to eq('Test Lesson')
    end

    it 'does not return the raw exception message' do
      response = described_class.call(lesson:, lesson_params:)
      expect(response[:error]).to eq('Error updating lesson: an unexpected error occurred')
    end
  end

  context 'when the lesson belongs to a class' do
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id]) }
    let(:lesson) { create(:lesson, school_class:, name: 'Test Lesson', user_id: teacher.id) }

    around do |example|
      ClimateControl.modify(SALESFORCE_ENABLED: 'true') { example.run }
    end

    before { lesson }

    it 'enqueues Salesforce::LessonSyncJob when the update succeeds' do
      expect { described_class.call(lesson:, lesson_params:) }
        .to have_enqueued_job(Salesforce::LessonSyncJob)
    end
  end
end
