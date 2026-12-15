# frozen_string_literal: true

require 'cancan/matchers'
require 'rails_helper'

RSpec.describe Ability do
  subject(:ability) { described_class.new(user) }

  let(:user_id) { SecureRandom.uuid }
  let(:project) { build(:project, user_id:) }
  let(:starter_project) { build(:project, user_id: nil) }

  describe 'TeacherInvitation' do
    let(:user) { build(:user, email: 'teacher@example.com') }

    it { is_expected.to be_able_to(:read, build(:teacher_invitation, email_address: user.email)) }
    it { is_expected.to be_able_to(:accept, build(:teacher_invitation, email_address: user.email)) }
    it { is_expected.not_to be_able_to(:read, build(:teacher_invitation, email_address: nil)) }
  end

  describe 'UserSetting' do
    let(:user) { build(:user) }

    it { is_expected.to be_able_to(:read, build(:user_setting, user_id: user.id)) }
    it { is_expected.to be_able_to(:update, build(:user_setting, user_id: user.id)) }
    it { is_expected.not_to be_able_to(:read, build(:user_setting)) }
    it { is_expected.not_to be_able_to(:update, build(:user_setting)) }

    context 'with no user' do
      let(:user) { nil }

      it { is_expected.not_to be_able_to(:read, build(:user_setting)) }
    end
  end

  describe 'ScratchAsset' do
    context 'with an Experience CS admin' do
      let(:user) { build(:experience_cs_admin_user) }

      it { is_expected.to be_able_to(:create_global, ScratchAsset) }
    end

    context 'with a standard user' do
      let(:user) { build(:user) }

      it { is_expected.not_to be_able_to(:create_global, ScratchAsset) }
    end
  end

  describe 'Experience CS service account' do
    let(:user) do
      build(
        :user,
        id: User::EXPERIENCE_CS_SERVICE_ACCOUNT_ID,
        roles: 'experience-cs-admin'
      )
    end
    let(:school_project) do
      build(
        :project,
        school_id: SecureRandom.uuid,
        user_id: SecureRandom.uuid,
        locale: nil,
        project_type: Project::Types::CODE_EDITOR_SCRATCH
      )
    end

    it { is_expected.not_to be_able_to(:update, school_project) }
    it { is_expected.not_to be_able_to(:create, school_project) }
    it { is_expected.not_to be_able_to(:show, school_project) }
  end

  describe 'Project' do
    context 'with no user' do
      let(:user) { nil }

      context 'with a starter project' do
        it { is_expected.not_to be_able_to(:index, starter_project) }
        it { is_expected.to be_able_to(:show, starter_project) }
        it { is_expected.not_to be_able_to(:create, starter_project) }
        it { is_expected.not_to be_able_to(:update, starter_project) }
        it { is_expected.not_to be_able_to(:destroy, starter_project) }
      end

      context 'with an owned project' do
        it { is_expected.not_to be_able_to(:index, project) }
        it { is_expected.not_to be_able_to(:show, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.not_to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end
    end

    context 'with a standard user' do
      let(:user) { build(:user, id: user_id) }
      let(:another_project) { build(:project) }

      context 'with a starter project' do
        it { is_expected.not_to be_able_to(:index, starter_project) }
        it { is_expected.to be_able_to(:show, starter_project) }
        it { is_expected.not_to be_able_to(:create, starter_project) }
        it { is_expected.not_to be_able_to(:update, starter_project) }
        it { is_expected.not_to be_able_to(:destroy, starter_project) }
      end

      context 'with own project' do
        it { is_expected.to be_able_to(:read, project) }
        it { is_expected.to be_able_to(:create, project) }
        it { is_expected.to be_able_to(:update, project) }
        it { is_expected.to be_able_to(:destroy, project) }
      end

      context 'with another user\'s project' do
        it { is_expected.not_to be_able_to(:read, another_project) }
        it { is_expected.not_to be_able_to(:create, another_project) }
        it { is_expected.not_to be_able_to(:update, another_project) }
        it { is_expected.not_to be_able_to(:destroy, another_project) }
      end
    end

    context 'with a teacher' do
      let(:user) { build(:teacher, id: user_id) }
      let(:another_project) { build(:project) }

      context 'with a starter project' do
        it { is_expected.not_to be_able_to(:index, starter_project) }
        it { is_expected.to be_able_to(:show, starter_project) }
        it { is_expected.not_to be_able_to(:create, starter_project) }
        it { is_expected.not_to be_able_to(:update, starter_project) }
        it { is_expected.not_to be_able_to(:destroy, starter_project) }
      end

      context 'with own project' do
        it { is_expected.to be_able_to(:read, project) }
        it { is_expected.to be_able_to(:create, project) }
        it { is_expected.to be_able_to(:update, project) }
        it { is_expected.to be_able_to(:destroy, project) }
      end

      context 'with another user\'s project' do
        it { is_expected.not_to be_able_to(:read, another_project) }
        it { is_expected.not_to be_able_to(:create, another_project) }
        it { is_expected.not_to be_able_to(:update, another_project) }
        it { is_expected.not_to be_able_to(:destroy, another_project) }
      end
    end

    context 'with an owner' do
      let(:user) { build(:owner, id: user_id) }
      let(:another_project) { build(:project) }

      context 'with a starter project' do
        it { is_expected.not_to be_able_to(:index, starter_project) }
        it { is_expected.to be_able_to(:show, starter_project) }
        it { is_expected.not_to be_able_to(:create, starter_project) }
        it { is_expected.not_to be_able_to(:update, starter_project) }
        it { is_expected.not_to be_able_to(:destroy, starter_project) }
      end

      context 'with own project' do
        it { is_expected.to be_able_to(:read, project) }
        it { is_expected.to be_able_to(:create, project) }
        it { is_expected.to be_able_to(:update, project) }
        it { is_expected.to be_able_to(:destroy, project) }
      end

      context 'with another user\'s project' do
        it { is_expected.not_to be_able_to(:read, another_project) }
        it { is_expected.not_to be_able_to(:create, another_project) }
        it { is_expected.not_to be_able_to(:update, another_project) }
        it { is_expected.not_to be_able_to(:destroy, another_project) }
      end
    end

    context 'with a student' do
      let(:user) { build(:student, id: user_id) }
      let(:another_project) { build(:project) }

      context 'with a starter project' do
        it { is_expected.not_to be_able_to(:index, starter_project) }
        it { is_expected.to be_able_to(:show, starter_project) }
        it { is_expected.not_to be_able_to(:create, starter_project) }
        it { is_expected.not_to be_able_to(:update, starter_project) }
        it { is_expected.not_to be_able_to(:destroy, starter_project) }
      end

      context 'with own project' do
        it { is_expected.to be_able_to(:read, project) }
        it { is_expected.to be_able_to(:create, project) }
        it { is_expected.to be_able_to(:update, project) }
        it { is_expected.to be_able_to(:destroy, project) }
      end

      context 'with another user\'s project' do
        it { is_expected.not_to be_able_to(:read, another_project) }
        it { is_expected.not_to be_able_to(:create, another_project) }
        it { is_expected.not_to be_able_to(:update, another_project) }
        it { is_expected.not_to be_able_to(:destroy, another_project) }
      end
    end

    context 'with an experience-cs admin' do
      let(:user) { build(:experience_cs_admin_user, id: user_id) }
      let(:another_project) { build(:project) }

      context 'with a starter project' do
        it { is_expected.to be_able_to(:read, starter_project) }
        it { is_expected.to be_able_to(:create, starter_project) }
        it { is_expected.to be_able_to(:update, starter_project) }
        it { is_expected.to be_able_to(:destroy, starter_project) }
      end

      context 'with own project' do
        it { is_expected.to be_able_to(:read, project) }
        it { is_expected.to be_able_to(:create, project) }
        it { is_expected.to be_able_to(:update, project) }
        it { is_expected.to be_able_to(:destroy, project) }
      end

      context 'with another user\'s project' do
        it { is_expected.not_to be_able_to(:read, another_project) }
        it { is_expected.not_to be_able_to(:create, another_project) }
        it { is_expected.not_to be_able_to(:update, another_project) }
        it { is_expected.not_to be_able_to(:destroy, another_project) }
      end
    end

    context "with a teacher's project where the lesson is visible to students" do
      let(:user) { create(:user) }
      let(:school) { create(:school) }
      let(:teacher) { create(:teacher, school:) }
      let(:school_class) { build(:school_class, school:, teacher_ids: [teacher.id]) }
      let(:lesson) { build(:lesson, school:, school_class:, user_id: teacher.id, visibility: 'students') }
      let!(:project) { build(:project, school:, lesson:, user_id: teacher.id) }

      context 'when user is a school owner' do
        before do
          create(:owner_role, user_id: user.id, school:)
        end

        it { is_expected.to be_able_to(:read, project) }
        it { is_expected.to be_able_to(:show_context, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:set_finished, project.school_project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end

      context 'when user is another teacher in the same school' do
        before do
          create(:teacher_role, user_id: user.id, school:)
        end

        it { is_expected.not_to be_able_to(:read, project) }
        it { is_expected.not_to be_able_to(:show_context, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.not_to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:set_finished, project.school_project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end

      context 'when user is a school student and belongs to the teachers class' do
        before do
          create(:student_role, user_id: user.id, school:)
          create(:class_student, school_class:, student_id: user.id)
        end

        it { is_expected.to be_able_to(:read, project) }
        it { is_expected.to be_able_to(:show_context, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.not_to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:set_finished, project.school_project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end

      context 'when user is a school student and does not belong to the teachers class' do
        before do
          create(:student_role, user_id: user.id, school:)
        end

        it { is_expected.not_to be_able_to(:read, project) }
        it { is_expected.not_to be_able_to(:show_context, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.not_to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:set_finished, project.school_project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end
    end

    context 'with a teachers project where the lesson is not visible to students' do
      let(:user) { create(:user) }
      let(:school) { create(:school) }
      let(:teacher) { create(:teacher, school:) }
      let(:school_class) { build(:school_class, school:, teacher_ids: [teacher.id]) }
      let(:lesson) { build(:lesson, school:, school_class:, user_id: teacher.id, visibility: 'teachers') }
      let!(:project) { build(:project, school:, lesson:, user_id: teacher.id) }

      context 'when user is a school owner' do
        before do
          create(:owner_role, user_id: user.id, school:)
        end

        it { is_expected.to be_able_to(:read, project) }
        it { is_expected.to be_able_to(:show_context, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:set_finished, project.school_project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end

      context 'when user is another teacher in the same school' do
        before do
          create(:teacher_role, user_id: user.id, school:)
        end

        it { is_expected.not_to be_able_to(:read, project) }
        it { is_expected.not_to be_able_to(:show_context, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.not_to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:set_finished, project.school_project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end

      context 'when user is a school student and belongs to the teachers class' do
        before do
          create(:student_role, user_id: user.id, school:)
          create(:class_student, school_class:, student_id: user.id)
        end

        it { is_expected.not_to be_able_to(:read, project) }
        it { is_expected.not_to be_able_to(:show_context, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.not_to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:set_finished, project.school_project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end

      context 'when user is a school student and does not belong to the teachers class' do
        before do
          create(:student_role, user_id: user.id, school:)
        end

        it { is_expected.not_to be_able_to(:read, project) }
        it { is_expected.not_to be_able_to(:show_context, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.not_to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:set_finished, project.school_project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end
    end

    # TODO: Handle other visibilities

    context "with a remix of a teacher's project" do
      let(:school) { create(:school) }
      let(:student) { create(:student, school:) }
      let(:teacher) { create(:teacher, school:) }
      let(:another_teacher) { create(:teacher, school:) }
      let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id, another_teacher.id]) }
      let(:class_member) { create(:class_student, school_class:, student_id: student.id) }
      let(:lesson) { create(:lesson, school:, school_class:, user_id: teacher.id, visibility: 'students') }
      let(:original_project) { create(:project, school:, lesson:, user_id: teacher.id) }
      let!(:remixed_project) { create(:project, school:, user_id: student.id, remixed_from_id: original_project.id) }
      let(:feedback) { build(:feedback, user_id:, school_project: remixed_project&.school_project) }

      context 'when user is the student' do
        let(:user) { student }

        it { is_expected.to be_able_to(:read, remixed_project) }
        it { is_expected.not_to be_able_to(:create, feedback) }
        it { is_expected.to be_able_to(:read, feedback) }
        it { is_expected.to be_able_to(:set_read, feedback) }
        it { is_expected.not_to be_able_to(:destroy, feedback) }
        it { is_expected.to be_able_to(:create, remixed_project) }
        it { is_expected.to be_able_to(:update, remixed_project) }
        it { is_expected.not_to be_able_to(:destroy, remixed_project) }
        it { is_expected.to be_able_to(:set_finished, remixed_project.school_project) }
        it { is_expected.to be_able_to(:unsubmit, remixed_project.school_project) }
        it { is_expected.to be_able_to(:submit, remixed_project.school_project) }
        it { is_expected.not_to be_able_to(:return, remixed_project.school_project) }
        it { is_expected.not_to be_able_to(:complete, remixed_project.school_project) }
      end

      context 'when user is a student and the lesson is not visible to students' do
        let(:user) { student }

        before do
          lesson.update(visibility: 'teachers')
        end

        it { is_expected.not_to be_able_to(:read, remixed_project) }
        it { is_expected.not_to be_able_to(:create, remixed_project) }
        it { is_expected.not_to be_able_to(:update, remixed_project) }
        it { is_expected.not_to be_able_to(:destroy, remixed_project) }
      end

      context 'when user is teacher that does not own the orginal project' do
        let(:user) { create(:teacher, school:) }

        it { is_expected.not_to be_able_to(:read, remixed_project) }
        it { is_expected.not_to be_able_to(:show_context, remixed_project) }
        it { is_expected.not_to be_able_to(:create, feedback) }
        it { is_expected.not_to be_able_to(:read, feedback) }
        it { is_expected.not_to be_able_to(:set_read, feedback) }
        it { is_expected.not_to be_able_to(:destroy, feedback) }
        it { is_expected.not_to be_able_to(:create, remixed_project) }
        it { is_expected.not_to be_able_to(:update, remixed_project) }
        it { is_expected.not_to be_able_to(:destroy, remixed_project) }
        it { is_expected.not_to be_able_to(:set_finished, remixed_project.school_project) }
        it { is_expected.not_to be_able_to(:unsubmit, remixed_project.school_project) }
        it { is_expected.not_to be_able_to(:submit, remixed_project.school_project) }
        it { is_expected.not_to be_able_to(:return, remixed_project.school_project) }
        it { is_expected.not_to be_able_to(:complete, remixed_project.school_project) }
      end

      context 'when user is teacher that owns the orginal project' do
        let(:user) { teacher }

        it { is_expected.to be_able_to(:read, remixed_project) }
        it { is_expected.to be_able_to(:show_context, remixed_project) }
        it { is_expected.to be_able_to(:create, feedback) }
        it { is_expected.to be_able_to(:read, feedback) }
        it { is_expected.not_to be_able_to(:set_read, feedback) }
        it { is_expected.to be_able_to(:destroy, feedback) }
        it { is_expected.not_to be_able_to(:create, remixed_project) }
        it { is_expected.not_to be_able_to(:update, remixed_project) }
        it { is_expected.not_to be_able_to(:destroy, remixed_project) }
        it { is_expected.not_to be_able_to(:set_finished, remixed_project.school_project) }
        it { is_expected.to be_able_to(:unsubmit, remixed_project.school_project) }
        it { is_expected.not_to be_able_to(:submit, remixed_project.school_project) }
        it { is_expected.to be_able_to(:return, remixed_project.school_project) }
        it { is_expected.to be_able_to(:complete, remixed_project.school_project) }
      end

      context 'when remix school_id does not match the parent lesson project school' do
        let(:user) { teacher }
        let!(:cross_school_remix) do
          other_school = create(:school)
          other_student = create(:student, school: other_school)
          create(:project, school: other_school, user_id: other_student.id, remixed_from_id: original_project.id)
        end

        it { is_expected.not_to be_able_to(:read, cross_school_remix) }
        it { is_expected.not_to be_able_to(:show_context, cross_school_remix) }
        it { is_expected.not_to be_able_to(:return, cross_school_remix.school_project) }
      end

      context 'when user is another teacher of the class' do
        let(:user) { another_teacher }

        it { is_expected.to be_able_to(:read, original_project) }
        it { is_expected.to be_able_to(:create, feedback) }
        it { is_expected.to be_able_to(:read, feedback) }
        it { is_expected.not_to be_able_to(:set_read, feedback) }
        it { is_expected.to be_able_to(:destroy, feedback) }
        it { is_expected.not_to be_able_to(:create, original_project) }
        it { is_expected.to be_able_to(:update, original_project) }

        it { is_expected.to be_able_to(:read, remixed_project) }
        it { is_expected.to be_able_to(:show_context, remixed_project) }
        it { is_expected.not_to be_able_to(:create, remixed_project) }
        it { is_expected.not_to be_able_to(:update, remixed_project) }
        it { is_expected.not_to be_able_to(:destroy, remixed_project) }
        it { is_expected.not_to be_able_to(:set_finished, remixed_project.school_project) }
        it { is_expected.to be_able_to(:unsubmit, remixed_project.school_project) }
        it { is_expected.not_to be_able_to(:submit, remixed_project.school_project) }
        it { is_expected.to be_able_to(:return, remixed_project.school_project) }
        it { is_expected.to be_able_to(:complete, remixed_project.school_project) }
      end
    end
  end

  describe 'Component' do
    let(:starter_project_component) { build(:component, project: starter_project) }
    let(:component) { build(:component, project:) }

    context 'when no user' do
      let(:user) { nil }

      context 'with a component from a starter project' do
        it { is_expected.not_to be_able_to(:index, starter_project_component) }
        it { is_expected.to be_able_to(:show, starter_project_component) }
        it { is_expected.not_to be_able_to(:create, starter_project_component) }
        it { is_expected.not_to be_able_to(:update, starter_project_component) }
        it { is_expected.not_to be_able_to(:destroy, starter_project_component) }
      end

      context 'with a component from an owned project' do
        it { is_expected.not_to be_able_to(:index, component) }
        it { is_expected.not_to be_able_to(:show, component) }
        it { is_expected.not_to be_able_to(:create, component) }
        it { is_expected.not_to be_able_to(:update, component) }
        it { is_expected.not_to be_able_to(:destroy, component) }
      end
    end

    context 'when user present' do
      let(:user) { build(:user, id: user_id) }

      context 'with a component from a starter project' do
        it { is_expected.not_to be_able_to(:index, starter_project_component) }
        it { is_expected.to be_able_to(:show, starter_project_component) }
        it { is_expected.not_to be_able_to(:create, starter_project_component) }
        it { is_expected.not_to be_able_to(:update, starter_project_component) }
        it { is_expected.not_to be_able_to(:destroy, starter_project_component) }
      end

      context 'with own project' do
        it { is_expected.to be_able_to(:read, component) }
        it { is_expected.to be_able_to(:create, component) }
        it { is_expected.to be_able_to(:update, component) }
        it { is_expected.to be_able_to(:destroy, component) }
      end

      context 'with another user\'s project' do
        let(:another_project) { build(:project) }
        let(:another_project_component) { build(:component, project: another_project) }

        it { is_expected.not_to be_able_to(:read, another_project_component) }
        it { is_expected.not_to be_able_to(:create, another_project_component) }
        it { is_expected.not_to be_able_to(:update, another_project_component) }
        it { is_expected.not_to be_able_to(:destroy, another_project_component) }
      end
    end
  end

  describe 'School' do
    let(:school) { create(:school) }
    let(:user) { build(:user) }

    context 'when user is a school owner' do
      before do
        create(:owner_role, user_id: user.id, school:)
      end

      it { is_expected.to be_able_to(:read, school) }
      it { is_expected.to be_able_to(:update, school) }

      it 'cannot interact with an inactive school' do
        school.update!(archived_at: Time.current)
        expect(ability).not_to be_able_to(:read, school)
      end
    end

    context 'when user is a school teacher' do
      before do
        create(:teacher_role, user_id: user.id, school:)
      end

      it { is_expected.to be_able_to(:read, school) }
      it { is_expected.not_to be_able_to(:update, school) }
      it { is_expected.not_to be_able_to(:destroy, school) }

      it 'cannot interact with an inactive school' do
        school.update!(archived_at: Time.current)
        expect(ability).not_to be_able_to(:read, school)
      end
    end

    context 'when user is a school student' do
      before do
        create(:student_role, user_id: user.id, school:)
      end

      it { is_expected.to be_able_to(:read, school) }
      it { is_expected.not_to be_able_to(:update, school) }
      it { is_expected.not_to be_able_to(:destroy, school) }

      it 'cannot interact with an inactive school' do
        school.update(archived_at: Time.current)
        expect(ability).not_to be_able_to(:read, school)
      end

      context 'with a starter project' do
        it { is_expected.not_to be_able_to(:index, starter_project) }
        it { is_expected.to be_able_to(:show, starter_project) }
        it { is_expected.not_to be_able_to(:create, starter_project) }
        it { is_expected.not_to be_able_to(:update, starter_project) }
        it { is_expected.not_to be_able_to(:destroy, starter_project) }
      end

      context 'with an owned project' do
        it { is_expected.not_to be_able_to(:index, project) }
        it { is_expected.not_to be_able_to(:show, project) }
        it { is_expected.not_to be_able_to(:create, project) }
        it { is_expected.not_to be_able_to(:update, project) }
        it { is_expected.not_to be_able_to(:destroy, project) }
      end
    end
  end

  describe 'SchoolMembers' do
    let(:school) { create(:school) }
    let(:owner) { create(:owner, school:) }
    let(:teacher) { create(:teacher, school:) }
    let(:student) { create(:student, school:) }

    context 'when user is a school owner' do
      let(:user) { owner }

      it { is_expected.to be_able_to(:read, :school_member) }
    end

    context 'when user is a school teacher' do
      let(:user) { teacher }

      it { is_expected.to be_able_to(:read, :school_member) }
    end

    context 'when user is a school student' do
      let(:user) { student }

      it { is_expected.not_to be_able_to(:read, :school_member) }
    end

    context 'when user is not authenticated' do
      let(:user) { nil }

      it { is_expected.not_to be_able_to(:read, :school_member) }
    end
  end

  describe 'SchoolClass' do
    let(:school) { create(:school) }
    let(:other_school) { create(:school) }
    let(:teacher) { create(:teacher, school: school) }
    let(:owner) { create(:owner, school: school) }
    let(:other_teacher) { create(:teacher, school: other_school) }
    let(:own_school_class_saved) { create(:school_class, school: school, teacher_ids: [teacher.id]) }
    let(:other_school_class_saved) { create(:school_class, school: other_school, teacher_ids: [other_teacher.id]) }

    context 'when user is a school student' do
      let(:user) { create(:student, school: school) }
      let(:own_school_class) { SchoolClass.new(school: school) }
      let(:other_school_class) { SchoolClass.new(school: other_school) }

      it { is_expected.not_to be_able_to(:create, own_school_class) }
      it { is_expected.not_to be_able_to(:import, own_school_class) }
      it { is_expected.not_to be_able_to(:read, own_school_class_saved) }
      it { is_expected.not_to be_able_to(:update, own_school_class_saved) }
      it { is_expected.not_to be_able_to(:destroy, own_school_class_saved) }
      it { is_expected.not_to be_able_to(:create, other_school_class) }
      it { is_expected.not_to be_able_to(:import, other_school_class) }
      it { is_expected.not_to be_able_to(:read, other_school_class_saved) }
      it { is_expected.not_to be_able_to(:update, other_school_class_saved) }
      it { is_expected.not_to be_able_to(:destroy, other_school_class_saved) }
    end

    context 'when user is a school teacher' do
      let(:user) { teacher }

      let(:own_school_class) { SchoolClass.new(school: school) }
      let(:other_school_class) { SchoolClass.new(school: other_school) }

      it { is_expected.to be_able_to(:create, own_school_class) }
      it { is_expected.to be_able_to(:import, own_school_class) }
      it { is_expected.not_to be_able_to(:create, other_school_class) }
      it { is_expected.not_to be_able_to(:import, other_school_class) }
      it { is_expected.to be_able_to(:read, own_school_class_saved) }
      it { is_expected.to be_able_to(:update, own_school_class_saved) }
      it { is_expected.to be_able_to(:destroy, own_school_class_saved) }
      it { is_expected.not_to be_able_to(:read, other_school_class_saved) }
      it { is_expected.not_to be_able_to(:update, other_school_class_saved) }
      it { is_expected.not_to be_able_to(:destroy, other_school_class_saved) }
    end

    context 'when user is a school owner' do
      let(:user) { owner }

      let(:own_school_class) { SchoolClass.new(school: school) }
      let(:other_school_class) { SchoolClass.new(school: other_school) }

      it { is_expected.to be_able_to(:create, own_school_class) }
      it { is_expected.to be_able_to(:import, own_school_class) }
      it { is_expected.to be_able_to(:read, own_school_class_saved) }
      it { is_expected.to be_able_to(:update, own_school_class_saved) }
      it { is_expected.to be_able_to(:destroy, own_school_class_saved) }
      it { is_expected.not_to be_able_to(:create, other_school_class) }
      it { is_expected.not_to be_able_to(:import, other_school_class) }
      it { is_expected.not_to be_able_to(:read, other_school_class_saved) }
      it { is_expected.not_to be_able_to(:update, other_school_class_saved) }
      it { is_expected.not_to be_able_to(:destroy, other_school_class_saved) }
    end
  end

  describe 'Google Auth' do
    context 'with no user' do
      let(:user) { nil }

      it { is_expected.not_to be_able_to(:exchange_code, :google_auth) }
    end

    context 'with a standard user (no school)' do
      let(:user) { build(:user) }

      it { is_expected.not_to be_able_to(:exchange_code, :google_auth) }
    end

    context 'with a school teacher' do
      let(:user) { create(:user) }
      let(:school) { create(:school) }

      before do
        create(:teacher_role, user_id: user.id, school:)
      end

      it { is_expected.to be_able_to(:exchange_code, :google_auth) }
    end

    context 'with a school owner' do
      let(:user) { create(:user) }
      let(:school) { create(:school) }

      before do
        create(:owner_role, user_id: user.id, school:)
      end

      it { is_expected.to be_able_to(:exchange_code, :google_auth) }
    end

    context 'with a school student' do
      let(:user) { create(:user) }
      let(:school) { create(:school) }

      before do
        create(:student_role, user_id: user.id, school:)
      end

      it { is_expected.not_to be_able_to(:exchange_code, :google_auth) }
    end
  end

  describe 'Projects of a teacher removed from their school' do
    subject(:ability) { described_class.new(teacher) }

    let(:school) { create(:school) }
    let(:teacher) { create(:teacher, school:) }
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id]) }
    let(:lesson) { create(:lesson, school:, school_class:, user_id: teacher.id) }
    let!(:starter_project) { lesson.project.tap { |project| project.update!(school:) } }
    let!(:personal_project) { create(:project, user_id: teacher.id) }

    before { SchoolTeacher::Remove.call(school:, teacher_id: teacher.id) }

    it { is_expected.not_to be_able_to(:read, starter_project) }
    it { is_expected.not_to be_able_to(:update, starter_project) }
    it { is_expected.not_to be_able_to(:destroy, starter_project) }
    it { is_expected.not_to be_able_to(:show, build(:component, project: starter_project)) }
    it { is_expected.to be_able_to(:read, personal_project) }

    it 'does not list the school project as accessible' do
      expect(Project.accessible_by(ability)).to contain_exactly(personal_project)
    end
  end

  describe 'Lessons of a teacher removed from their school' do
    let(:school) { create(:school) }
    let(:teacher) { create(:teacher, school:) }
    let(:co_teacher) { create(:teacher, school:) }
    let(:owner) { create(:owner, school:) }
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id, co_teacher.id]) }
    let(:lesson) { create(:lesson, school_class:, user_id: teacher.id, visibility: 'teachers') }
    let!(:starter_project) { lesson.project.tap { |project| project.update!(school:) } }

    before { SchoolTeacher::Remove.call(school:, teacher_id: teacher.id) }

    it 'stops the removed teacher updating the lesson or its starter project' do
      ability = described_class.new(teacher)

      expect([ability.can?(:update, lesson), ability.can?(:update, starter_project)]).to eq([false, false])
    end

    it 'lets a remaining class teacher update the lesson and its starter project' do
      ability = described_class.new(co_teacher)

      expect([ability.can?(:update, lesson), ability.can?(:update, starter_project)]).to eq([true, true])
    end

    it 'lets the school owner update the lesson and its starter project' do
      ability = described_class.new(owner)

      expect([ability.can?(:update, lesson), ability.can?(:update, starter_project)]).to eq([true, true])
    end
  end
end
