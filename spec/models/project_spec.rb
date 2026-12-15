# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Project, :versioning do
  let(:school) { create(:school) }

  describe 'associations' do
    it { is_expected.to belong_to(:school).optional(true) }
    it { is_expected.to belong_to(:lesson).optional(true) }
    it { is_expected.to belong_to(:parent).optional(true) }
    it { is_expected.to belong_to(:source_project).optional(true) }
    it { is_expected.to have_many(:remixes).dependent(:nullify) }
    it { is_expected.to have_many(:components) }
    it { is_expected.to have_many(:scratch_assets).dependent(:destroy) }
    it { is_expected.to have_many(:project_errors).dependent(:nullify) }
    it { is_expected.to have_many(:derived_projects).dependent(:nullify) }
    it { is_expected.to have_many_attached(:images) }
    it { is_expected.to have_many_attached(:videos) }
    it { is_expected.to have_many_attached(:audio) }
    it { is_expected.to have_one(:school_project).dependent(:destroy) }

    it 'purges attached images' do
      expect(described_class.reflect_on_attachment(:images).options[:dependent]).to eq(:purge_later)
    end

    it 'purges attached videos' do
      expect(described_class.reflect_on_attachment(:videos).options[:dependent]).to eq(:purge_later)
    end

    it 'purges attached audio' do
      expect(described_class.reflect_on_attachment(:audio).options[:dependent]).to eq(:purge_later)
    end
  end

  describe 'validations' do
    let(:project) { create(:project) }
    let(:identifier) { project.identifier }

    it 'has a valid default factory' do
      expect(build(:project)).to be_valid
    end

    it 'can save the default factory' do
      expect { build(:project).save! }.not_to raise_error
    end

    it 'is invalid if no user or locale' do
      invalid_project = build(:project, locale: nil, user_id: nil)
      expect(invalid_project).not_to be_valid
    end

    it 'is valid if user but no locale' do
      valid_project = build(:project, locale: nil)
      expect(valid_project).to be_valid
    end

    it 'is valid without an origin' do
      valid_project = build(:project, origin: nil)
      expect(valid_project).to be_valid
    end

    it 'is valid with a known origin' do
      valid_project = build(:project, origin: Project::Origins::EXPERIENCE_CS)
      expect(valid_project).to be_valid
    end

    it 'is invalid with an unrecognised origin' do
      invalid_project = build(:project, origin: 'invalid_origin')
      expect(invalid_project).not_to be_valid
    end

    it 'is invalid with an unrecognised project type' do
      invalid_project = build(:project, project_type: 'scratch')
      expect(invalid_project).not_to be_valid
    end

    it 'is valid without a source project' do
      valid_project = build(:project, source_project: nil)
      expect(valid_project).to be_valid
    end

    it 'allows a public Code Classroom Blocks project to have instructions' do
      project = build(
        :project,
        instructions: '<p>Project instructions</p>',
        locale: 'en',
        project_type: Project::Types::CODE_EDITOR_SCRATCH,
        user_id: nil
      )

      expect(project).to be_valid
    end

    it 'does not allow another type of public project to have instructions' do
      project = build(
        :project,
        instructions: '<p>Project instructions</p>',
        locale: 'en',
        project_type: Project::Types::PYTHON,
        user_id: nil
      )

      expect(project).not_to be_valid
    end

    it 'is invalid if school_id but no school project' do
      invalid_project = build(:project, school_id: SecureRandom.uuid)
      expect(invalid_project).not_to be_valid
    end

    it 'is invalid if school_id and school project with different school_id' do
      invalid_project = build(:project, school_id: SecureRandom.uuid, school_project: build(:school_project, school_id: SecureRandom.uuid))
      expect(invalid_project).not_to be_valid
    end

    it 'is valid if school_id and school project with matching school_id' do
      school_id = SecureRandom.uuid
      valid_project = build(:project, school_id:, school_project: build(:school_project, school_id:))
      expect(valid_project).to be_valid
    end

    it 'is invalid if a school project with lesson and class but user is not class member' do
      school = create(:school)
      teacher = create(:teacher, school:)
      school_class = create(:school_class, school:, teacher_ids: [teacher.id])
      lesson = create(:lesson, school:, school_class:, user_id: teacher.id)
      invalid_project = build(:project, school:, lesson:, user_id: SecureRandom.uuid)

      expect(invalid_project).not_to be_valid
    end

    context 'with same identifier and same user as existing project' do
      let(:user_id) { project.user_id }

      it 'is invalid if identifier in use by same user in the same locale' do
        new_project = build(:project, identifier:, user_id:, locale: project.locale)
        expect(new_project).not_to be_valid
      end

      it 'is valid if identifier only in use by the user in the another locale' do
        new_project = build(:project, identifier:, user_id:, locale: 'another_locale')
        expect(new_project).to be_valid
      end
    end

    context 'with same identifier but different user as existing project' do
      let(:user_id) { 'another_user' }

      it 'is invalid if identifier in use by another user in same locale' do
        new_project = build(:project, identifier:, user_id:, locale: project.locale)
        expect(new_project).not_to be_valid
      end

      it 'is invalid if identifier in use in another locale by another user' do
        new_project = build(:project, identifier:, user_id:, locale: 'another_locale')
        expect(new_project).not_to be_valid
      end
    end

    context 'when the project has a school' do
      before do
        project.update!(school: create(:school))
      end

      it 'requires that the user that has a role within the school' do
        project.user_id = SecureRandom.uuid
        expect(project).not_to be_valid
      end
    end

    context 'when the project has a lesson' do
      let(:school) { create(:school) }
      let(:teacher) { create(:teacher, school:) }
      let(:student) { create(:student, school:) }
      let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id]) }

      let(:lesson) { create(:lesson, school:, school_class:, user_id: teacher.id) }

      before do
        project.update!(lesson:, school:, user_id: lesson.user_id, identifier: 'something')
      end

      it 'is valid if the user is the owner of the lesson' do
        project.user_id = lesson.user_id
        expect(project).to be_valid
      end

      it 'is valid if the user is a school owner outside the class' do
        owner = create(:owner, school:)
        project.user_id = owner.id
        project.identifier = 'unique-owner-identifier'

        expect(project).to be_valid
      end

      it 'is invalid if the user is neither the owner nor a class member' do
        project.user_id = SecureRandom.uuid
        expect(project).not_to be_valid
      end

      it 'is invalid if the user is not a member of the lesson' do
        # Ensure student is not a class member
        project.user_id = student.id
        expect(project).not_to be_valid
      end

      it 'is valid if the user is a member of the lesson' do
        # Ensure the student is a class member
        create(:class_student, school_class:, student_id: student.id)
        project.user_id = student.id
        project.identifier = 'unique-student-identifier'
        expect(project).to be_valid
      end

      context 'when the user is no longer a teacher of the class' do
        let(:co_teacher) { create(:teacher, school:) }
        let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id, co_teacher.id]) }
        let(:class_membership_error) { a_string_including('is not a class member') }

        before do
          school_class.teachers.find_by!(teacher_id: teacher.id).destroy!
          project.reload
        end

        it 'can still be renamed' do
          project.name = 'Renamed'
          expect(project).to be_valid
        end

        it 'is invalid when a new project is created for the removed user' do
          new_project = build(:project, lesson:, school:, user_id: teacher.id, identifier: 'new-identifier')
          new_project.validate
          expect(new_project.errors[:user]).to include(class_membership_error)
        end

        it 'is invalid when moved to a lesson in a class the user is not in' do
          other_class = create(:school_class, school:, teacher_ids: [co_teacher.id])
          project.lesson = create(:lesson, school:, school_class: other_class, user_id: co_teacher.id)
          project.validate
          expect(project.errors[:user]).to include(class_membership_error)
        end

        it 'is invalid when the school changes' do
          project.school = create(:school)
          project.validate
          expect(project.errors[:user]).to include(class_membership_error)
        end

        it 'is invalid when the user changes to a school teacher outside the class' do
          project.user_id = create(:teacher, school:).id
          project.validate
          expect(project.errors[:user]).to include(class_membership_error)
        end
      end
    end
  end

  describe 'check_unique_not_null' do
    let(:saved_project) { create(:project) }

    it 'generates an identifier if nil' do
      unsaved_project = build(:project, identifier: nil)
      expect { unsaved_project.valid? }.to change { unsaved_project.identifier.nil? }.from(true).to(false)
    end
  end

  describe 'origin_cannot_change' do
    it 'allows an origin to be set on create' do
      expect { create(:project, origin: Project::Origins::EXPERIENCE_CS) }.not_to raise_error
    end

    it 'allows an origin to be set on a project that does not have one' do
      project = create(:project, origin: nil)
      expect { project.update!(origin: Project::Origins::EXPERIENCE_CS) }.not_to raise_error
    end

    it 'does not allow an origin to be updated once set' do
      project = create(:project, origin: Project::Origins::EXPERIENCE_CS)

      expect(project.update(origin: nil)).to be(false)
      expect(project.errors[:origin]).to include(/cannot be changed once set/)
    end
  end

  describe 'source project lineage' do
    let(:source_project) { create(:project) }

    it 'nullifies source_project_id on derived projects when the source project is destroyed' do
      project = create(:project, source_project:)

      source_project.destroy!

      expect(project.reload.source_project_id).to be_nil
    end
  end

  describe '#public_experience_cs_project?' do
    it 'returns true for a public Scratch project' do
      project = build(:project, project_type: described_class::Types::CODE_EDITOR_SCRATCH, user_id: nil, school_id: nil)

      expect(project).to be_public_experience_cs_project
    end

    it 'returns false for a user-owned project' do
      project = build(:project, project_type: described_class::Types::CODE_EDITOR_SCRATCH)

      expect(project).not_to be_public_experience_cs_project
    end

    it 'returns false for a school-owned project' do
      project = build(
        :project,
        project_type: described_class::Types::CODE_EDITOR_SCRATCH,
        user_id: nil,
        school_id: SecureRandom.uuid
      )

      expect(project).not_to be_public_experience_cs_project
    end

    it 'returns false for a non-Scratch project' do
      project = build(:project, project_type: described_class::Types::PYTHON, user_id: nil)

      expect(project).not_to be_public_experience_cs_project
    end
  end

  describe 'create_school_project_if_needed' do
    let(:teacher) { create(:teacher, school:) }
    let(:teacher_project) { create(:project, school_id: school.id, user_id: teacher.id) }
    let(:project) { create(:project) }

    it 'creates a school project if the project belongs to a school' do
      expect(teacher_project.school_project).to be_present
    end

    it 'gives the school project the same school_id as the project' do
      expect(teacher_project.school_project.school_id).to eq(school.id)
    end

    it 'does not create a school project if the project does not belong to a school' do
      expect(project.school_project).to be_nil
    end
  end

  describe '.students' do
    let(:student) { create(:student, school:, name: 'School Student') }
    let(:teacher) { create(:teacher, school:) }

    let(:student_attributes) do
      [{ id: student.id, name: student.name, username: student.username }]
    end

    before do
      stub_profile_api_list_school_students(school:, student_attributes:)
      allow(SafeguardingFlagService).to receive(:create_for_token)
    end

    it 'returns User instances for the current scope' do
      create(:project, school:, user_id: student.id)
      user = described_class.all.students(school, teacher).first
      expect(user.name).to eq('School Student')
    end

    it 'ignores members where no profile account exists' do
      stub_profile_api_list_school_students(school:, student_attributes: [])
      create(:project, school:, user_id: student.id)

      student = described_class.all.students(school, teacher).first
      expect(student).to be_nil
    end

    it 'ignores members not included in the current scope' do
      create(:project, school:, user_id: student.id)

      student = described_class.none.students(school, teacher).first
      expect(student).to be_nil
    end
  end

  describe '.with_students' do
    let(:student) { create(:student, school:) }
    let(:teacher) { create(:teacher, school:) }

    let(:student_attributes) do
      [{ id: student.id, name: student.name, username: student.username }]
    end

    before do
      stub_profile_api_list_school_students(school:, student_attributes:)
      allow(SafeguardingFlagService).to receive(:create_for_token)
    end

    it 'returns an array of class members paired with their User instance' do
      project = create(:project, user_id: student.id)

      pair = described_class.all.with_students(school, teacher).first
      students = described_class.all.students(school, teacher).first

      expect(pair).to eq([project, students])
    end

    it 'returns nil values for members where no profile account exists' do
      stub_profile_api_list_school_students(school:, student_attributes: [])
      project = create(:project, school:, user_id: student.id)

      pair = described_class.all.with_students(school, teacher).first
      expect(pair).to eq([project, nil])
    end

    it 'ignores members not included in the current scope' do
      create(:project)

      pair = described_class.none.with_students(school, teacher).first
      expect(pair).to be_nil
    end
  end

  describe '#with_student' do
    let(:student) { create(:student, school:) }
    let(:teacher) { create(:teacher, school:) }

    let(:student_attributes) do
      [{ id: student.id, name: student.name, username: student.username }]
    end

    before do
      stub_profile_api_list_school_students(school:, student_attributes:)
      allow(SafeguardingFlagService).to receive(:create_for_token)
    end

    it 'returns the class member paired with their User instance' do
      project = create(:project, school:, user_id: student.id)

      pair = project.with_student(teacher)
      student = described_class.all.students(school, teacher).first

      expect(pair).to eq([project, student])
    end

    it 'calls the Profile API to fetch the user' do
      project = create(:project, school:, user_id: student.id)

      allow(SchoolStudent::List).to receive(:call).and_call_original

      project.with_student(teacher)

      expect(SchoolStudent::List).to have_received(:call).with(
        school:,
        token: teacher.token,
        student_ids: [student.id]
      )
    end

    it 'returns a nil value if the member has no profile account' do
      stub_profile_api_list_school_students(school:, student_attributes: [])
      project = create(:project, school:, user_id: student.id)

      pair = project.with_student(teacher)
      expect(pair).to eq([project, nil])
    end

    context 'when current_user is a student' do
      it 'returns the project with nil user without calling Profile API' do
        project = create(:project, user_id: student.id, school_id: school.id)

        allow(SchoolStudent::List).to receive(:call)

        pair = project.with_student(student)

        expect(pair).to eq([project, nil])
        expect(SchoolStudent::List).not_to have_received(:call)
      end
    end
  end

  describe '#last_edited_at' do
    let(:project) { create(:project, updated_at: 1.day.ago) }
    let(:component) { create(:component, project:, updated_at: 2.days.ago) }

    it 'returns the project updated_at if most recent' do
      expect(project.last_edited_at).to eq(project.updated_at)
    end

    it 'returns the latest component updated_at if most recent' do
      latest_component = create(:component, project:, updated_at: 1.hour.ago)
      expect(project.last_edited_at).to eq(latest_component.updated_at)
    end
  end

  describe '#media' do
    let(:project) { create(:project, :with_attached_image, :with_attached_video, :with_attached_audio) }

    it 'returns all media files' do
      expect(project.media).to eq(project.images + project.videos + project.audio)
    end
  end

  describe '#instructions' do
    let(:project) { create(:project, school:, user_id: create(:teacher, school:).id) }

    it 'delegates to instruction_steps' do
      project.update!(instructions: [{ markdown_content: 'step 1' }])
      expect(project.instructions).to eq([{ 'markdown_content' => 'step 1' }])
      expect(project.instruction_steps).to eq([{ 'markdown_content' => 'step 1' }])
    end
  end

  describe 'auditing' do
    let(:school) { create(:school) }
    let(:teacher) { create(:teacher, school:) }
    let(:student) { create(:student, school:) }

    it 'enables auditing for projects with a school_id' do
      project_with_school = create(:project, user_id: student.id, school_id: school.id)
      expect(project_with_school.versions.length).to(eq(1))
    end

    it 'does not enable auditing for projects without a school_id' do
      project_without_school = create(:project, school_id: nil)
      expect(project_without_school.versions.length).to(eq(0))
    end
  end
end
