# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Lesson do
  before do
    stub_user_info_api_for(teacher)
  end

  let(:teacher) { create(:teacher, school:, name: 'School Teacher') }
  let(:school) { create(:school) }

  describe 'associations' do
    it 'optionally belongs to a school (library)' do
      lesson = create(:lesson, school:, user_id: teacher.id)
      expect(lesson.school).to be_a(School)
    end

    it 'optionally belongs to a school class' do
      school_class = create(:school_class, teacher_ids: [teacher.id], school:)

      lesson = create(:lesson, school_class:, school: school_class.school, user_id: teacher.id)
      expect(lesson.school_class).to be_a(SchoolClass)
    end

    it 'optionally belongs to a parent' do
      lesson = create(:lesson, parent: build(:lesson))
      expect(lesson.parent).to be_a(described_class)
    end

    it 'has many copies' do
      lesson = create(:lesson, copies: [build(:lesson), build(:lesson)])
      expect(lesson.copies.size).to eq(2)
    end

    it 'has one project' do
      user_id = SecureRandom.uuid
      lesson = create(:lesson, user_id:, project: build(:project, user_id:))
      expect(lesson.project).to be_a(Project)
    end
  end

  describe 'callbacks' do
    it 'can be destroyed' do
      lesson = create(:lesson)
      expect { lesson.destroy! }.not_to raise_error
    end

    it 'destroys associated project' do
      lesson = create(:lesson)
      project_id = lesson.project.id
      lesson.destroy!
      expect(Project.exists?(project_id)).to be(false)
    end
  end

  describe 'validations' do
    subject(:lesson) { build(:lesson, user_id: teacher.id) }

    it 'has a valid default factory' do
      expect(lesson).to be_valid
    end

    it 'can save the default factory' do
      expect { lesson.save! }.not_to raise_error
    end

    it 'requires a user_id' do
      lesson.user_id = ' '
      expect(lesson).not_to be_valid
    end

    it 'requires a UUID user_id' do
      lesson.user_id = 'invalid'
      expect(lesson).not_to be_valid
    end

    context 'when the lesson has a school' do
      before do
        lesson.update!(school:)
      end

      let(:school) { create(:school) }

      it 'requires that the user that has the school-owner or school-teacher role for the school' do
        student = create(:student, school:)
        lesson.user_id = student.id
        expect(lesson).not_to be_valid
      end
    end

    context 'when the lesson has a school_class' do
      before do
        lesson.update!(school_class: create(:school_class, teacher_ids: [teacher.id], school:))
      end

      let(:school) { create(:school) }

      it 'requires that the user that is a school-teacher for the school_class' do
        owner = create(:owner, school:)
        lesson.user_id = owner.id
        expect(lesson).not_to be_valid
      end

      it 'can still be updated after its user is removed from the school' do
        SchoolTeacher::Remove.call(school:, teacher_id: teacher.id)
        lesson.reload.name = 'Renamed lesson'
        expect(lesson).to be_valid
      end

      it 'can recalculate its submitted projects count after its user is removed from the school' do
        SchoolTeacher::Remove.call(school:, teacher_id: teacher.id)
        expect { lesson.reload.recalculate_submitted_projects_count! }.not_to raise_error
      end
    end

    it 'requires a name' do
      lesson.name = ' '
      expect(lesson).not_to be_valid
    end

    it 'requires a visibility' do
      lesson.visibility = ' '
      expect(lesson).not_to be_valid
    end

    it "requires a visibility that is either 'private', 'teachers', 'students' or 'public'" do
      lesson.visibility = 'invalid'
      expect(lesson).not_to be_valid
    end
  end

  describe '#school' do
    let(:school) { create(:school) }

    it 'is set from the school_class' do
      school_class = create(:school_class, teacher_ids: [teacher.id], school:)
      lesson = create(:lesson, school_class:, user_id: teacher.id)
      expect(lesson.school).to eq(lesson.school_class.school)
    end

    it 'is not nullified when there is no school_class' do
      lesson = create(:lesson, school:, user_id: teacher.id)
      expect(lesson.school).not_to eq(lesson.school_class&.school)
    end
  end

  describe '.users' do
    it 'returns User instances for the current scope' do
      create(:lesson, user_id: teacher.id)

      user = described_class.all.users.first
      expect(user.name).to eq('School Teacher')
    end

    it 'ignores members where no profile account exists' do
      user_id = SecureRandom.uuid
      stub_user_info_api_for_unknown_users(user_id:)
      create(:lesson, user_id:)

      user = described_class.all.users.first
      expect(user).to be_nil
    end

    it 'ignores members not included in the current scope' do
      create(:lesson)

      user = described_class.none.users.first
      expect(user).to be_nil
    end
  end

  describe '.with_users' do
    it 'returns an array of class members paired with their User instance' do
      lesson = create(:lesson, user_id: teacher.id)

      pair = described_class.all.with_users.first
      user = described_class.all.users.first

      expect(pair).to eq([lesson, user])
    end

    it 'returns nil values for members where no profile account exists' do
      user_id = SecureRandom.uuid
      stub_user_info_api_for_unknown_users(user_id:)
      lesson = create(:lesson, user_id:)

      pair = described_class.all.with_users.first
      expect(pair).to eq([lesson, nil])
    end

    it 'ignores members not included in the current scope' do
      create(:lesson)

      pair = described_class.none.with_users.first
      expect(pair).to be_nil
    end
  end

  describe '#with_user' do
    it 'returns the class member paired with their User instance' do
      lesson = create(:lesson, user_id: teacher.id)

      pair = lesson.with_user
      user = described_class.all.users.first

      expect(pair).to eq([lesson, user])
    end

    it 'returns a nil value if the member has no profile account' do
      user_id = SecureRandom.uuid
      stub_user_info_api_for_unknown_users(user_id:)
      lesson = create(:lesson, user_id:)

      pair = lesson.with_user
      expect(pair).to eq([lesson, nil])
    end
  end

  describe '#recalculate_submitted_projects_count!' do
    it 'sets the submitted projects count to 0 if there is no project' do
      lesson = create(:lesson, project: nil, submitted_projects_count: 3)

      lesson.recalculate_submitted_projects_count!

      expect(lesson.reload.submitted_projects_count).to eq(0)
    end

    it 'returns the count of submitted remixes of the lesson project' do
      student = create(:student, school:)
      lesson = create(:lesson, school:, user_id: teacher.id)

      remix_1 = create(:project, school:, remixed_from_id: lesson.project.id, user_id: student.id)
      remix_1.school_project.transition_status_to!(:submitted, remix_1.user_id)

      remix_2 = create(:project, school:, remixed_from_id: lesson.project.id, user_id: student.id)
      remix_2.school_project.transition_status_to!(:submitted, remix_2.user_id)

      create(:project, school:, remixed_from_id: lesson.project.id, user_id: student.id) # Not submitted

      lesson.update!(submitted_projects_count: 0)
      lesson.recalculate_submitted_projects_count!

      expect(lesson.reload.submitted_projects_count).to eq(2)
    end

    it 'ignores remixes marked finished via the Experience CS flow' do
      # finished=true is the Scratch / Experience CS completion signal and is counted
      # separately via Lesson#finished_projects_count. The Statesman-only column must
      # stay clean of it.
      student = create(:student, school:)
      lesson = create(:lesson, school:, user_id: teacher.id)

      finished_remix = create(:project, school:, remixed_from_id: lesson.project.id, user_id: student.id)
      finished_remix.school_project.update!(finished: true)

      lesson.update!(submitted_projects_count: 0)
      lesson.recalculate_submitted_projects_count!

      expect(lesson.reload.submitted_projects_count).to eq(0)
    end
  end

  describe '#finished_projects_count' do
    it 'returns 0 when no remixes exist' do
      lesson = create(:lesson, user_id: teacher.id)

      expect(lesson.finished_projects_count).to eq(0)
    end

    it 'counts remixes whose school_project has finished = true' do
      student = create(:student, school:)
      lesson = create(:lesson, school:, user_id: teacher.id)

      finished = create(:project, school:, remixed_from_id: lesson.project.id, user_id: student.id)
      finished.school_project.update!(finished: true)

      create(:project, school:, remixed_from_id: lesson.project.id, user_id: student.id) # not finished

      expect(lesson.finished_projects_count).to eq(1)
    end

    it 'does not count state-machine submitted remixes' do
      # Code Editor (state-machine) submissions are counted by submitted_projects_count;
      # they must not double up via this method.
      student = create(:student, school:)
      lesson = create(:lesson, school:, user_id: teacher.id)

      submitted = create(:project, school:, remixed_from_id: lesson.project.id, user_id: student.id)
      submitted.school_project.transition_status_to!(:submitted, submitted.user_id)

      expect(lesson.finished_projects_count).to eq(0)
    end
  end

  describe 'salesforce sync' do
    let(:school_class) { create(:school_class, teacher_ids: [teacher.id], school:) }

    around do |example|
      ClimateControl.modify(SALESFORCE_ENABLED: 'true') { example.run }
    end

    it 'enqueues Salesforce::LessonSyncJob on create when the lesson belongs to a class' do
      expect do
        create(:lesson, school:, school_class:, user_id: teacher.id)
      end.to have_enqueued_job(Salesforce::LessonSyncJob)
    end

    it 'does not enqueue Salesforce::LessonSyncJob for library lessons' do
      expect { create(:lesson, school:, user_id: teacher.id) }
        .not_to have_enqueued_job(Salesforce::LessonSyncJob)
    end

    context 'when SALESFORCE_ENABLED is false' do
      around do |example|
        ClimateControl.modify(SALESFORCE_ENABLED: 'false') { example.run }
      end

      it 'does not enqueue Salesforce::LessonSyncJob on create' do
        expect do
          create(:lesson, school:, school_class:, user_id: teacher.id)
        end.not_to have_enqueued_job(Salesforce::LessonSyncJob)
      end
    end
  end
end
