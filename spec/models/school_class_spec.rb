# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SchoolClass, :versioning do
  before do
    stub_user_info_api_for_users([teacher.id, second_teacher.id], users: [teacher, second_teacher])
  end

  let(:student) { create(:student, school:) }
  let(:teacher) { create(:teacher, school:, name: 'School Teacher') }
  let(:second_teacher) { create(:teacher, school:, name: 'Second Teacher') }
  let(:school) { create(:school) }

  describe 'associations' do
    it { is_expected.to belong_to(:school) }
    it { is_expected.to have_many(:students).dependent(:destroy) }
    it { is_expected.to have_many(:teachers).dependent(:destroy) }
    it { is_expected.to have_many(:lessons).dependent(:nullify) }
  end

  describe 'nested attributes' do
    it 'accepts nested attributes for teachers' do
      school_class_attributes = attributes_for(:school_class).merge(
        teachers_attributes: [
          { teacher_id: teacher.id },
          { teacher_id: second_teacher.id }
        ]
      )

      school_class = described_class.new(school_class_attributes)
      expect(school_class.teachers.map(&:teacher_id)).to eq([teacher.id, second_teacher.id])
    end
  end

  describe 'validations' do
    subject(:school_class) { build(:school_class, teacher_ids: [teacher.id, second_teacher.id], school:) }

    it 'has a valid default factory' do
      expect(school_class).to be_valid
    end

    it 'can save the default factory' do
      expect { school_class.save! }.not_to raise_error
    end

    it 'requires a school' do
      school_class.school = nil
      expect(school_class).not_to be_valid
    end

    it 'requires teacher_ids' do
      school_class_without_teacher = build(:school_class, teacher_ids: [], school:)
      expect(school_class_without_teacher).not_to be_valid
    end

    it 'requires teacher_ids when importing' do
      school_class_without_teacher = build(:school_class, teacher_ids: [], school:)
      expect(school_class_without_teacher).not_to be_valid(:import)
    end

    it 'allows an existing class to be updated after all its teachers are archived' do
      school_class.save!
      school_class.teachers.each(&:archive!)
      school_class.reload

      school_class.name = 'Renamed class'
      expect(school_class).to be_valid
    end

    it 'requires UUID teacher_ids' do
      school_class_with_invalid_teacher = build(:school_class, teacher_ids: ['invalid'], school:)
      expect(school_class_with_invalid_teacher).not_to be_valid
    end

    it 'requires a name' do
      school_class.name = ' '
      expect(school_class).not_to be_valid
    end

    it 'assigns class code before validating' do
      school_class.code = nil
      school_class.valid?
      expect(school_class.code).to match(/\d\d-\d\d-\d\d/)
    end

    it 'requires a unique class code within the same school' do
      school_class.save!
      school_class_with_duplicate_code = build(:school_class, school: school_class.school, code: school_class.code)
      school_class_with_duplicate_code.valid?
      expect(school_class_with_duplicate_code.errors[:code]).to include('has already been taken')
    end

    it 'permits a duplicate class code in a different school' do
      school_class.save!
      school_class_with_duplicate_code = build(:school_class, school: build(:school), code: school_class.code)
      expect(school_class_with_duplicate_code).to be_valid
    end

    it 'requires a valid class code format' do
      school_class.code = 'invalid'
      expect(school_class).not_to be_valid
    end

    it 'accepts a valid class code format' do
      school_class.code = '12-34-56'
      expect(school_class).to be_valid
    end

    it 'does not allow the class code to be changed' do
      school_class.code = '12-34-56'
      school_class.save!
      school_class.code = '65-43-21'
      expect(school_class).not_to be_valid
    end

    it 'allows import_origin to be google_classroom' do
      school_class.import_origin = :google_classroom
      school_class.import_id = 'classroom_123'
      expect(school_class).to be_valid
    end

    it 'does not allow invalid import_origin values' do
      school_class.import_origin = 'bad_origin'
      expect(school_class).not_to be_valid
      expect(school_class.errors[:import_origin]).to include('is not included in the list')
    end

    it 'allows import_id to be nil when import_origin is nil' do
      school_class.import_origin = nil
      school_class.import_id = nil
      expect(school_class).to be_valid
    end

    it 'requires unique import_id within the same school and import_origin' do
      school_class.import_origin = :google_classroom
      school_class.import_id = 'classroom_123'
      school_class.save!

      duplicate_school_class = build(:school_class,
                                     teacher_ids: [teacher.id],
                                     school: school_class.school,
                                     import_origin: :google_classroom,
                                     import_id: 'classroom_123')

      expect(duplicate_school_class).not_to be_valid
      expect(duplicate_school_class.errors[:import_id]).to include('has already been taken')
    end

    it 'permits duplicate import_id in different schools' do
      school_class.import_origin = :google_classroom
      school_class.import_id = 'classroom_123'
      school_class.save!

      different_school_class = build(:school_class,
                                     teacher_ids: [teacher.id],
                                     school: create(:school),
                                     import_origin: :google_classroom,
                                     import_id: 'classroom_123')

      expect(different_school_class).to be_valid
    end
  end

  describe '.teachers' do
    it 'returns User instances for the current scope' do
      create(:school_class, teacher_ids: [teacher.id, second_teacher.id], school:)

      teacher = described_class.all.teachers.first
      expect(teacher.name).to eq('School Teacher')
    end

    it 'ignores teachers where no profile account exists' do
      stub_user_info_api_for_unknown_users(user_id: teacher.id)
      create(:school_class, school:, teacher_ids: [teacher.id])

      teacher = described_class.all.teachers.first
      expect(teacher).to be_nil
    end

    it 'ignores teachers not included in the current scope' do
      create(:school_class, teacher_ids: [teacher.id], school:)

      teacher = described_class.none.teachers.first
      expect(teacher).to be_nil
    end
  end

  describe '.with_teachers' do
    it 'returns an array of class teachers paired with their User instance' do
      school_class = create(:school_class, teacher_ids: [teacher.id, second_teacher.id], school:)

      pair = described_class.all.with_teachers.first
      teacher = described_class.all.teachers.first

      expect(pair).to eq([school_class, [teacher, second_teacher]])
    end

    it 'returns nil values for teachers where no profile account exists' do
      stub_user_info_api_for_unknown_users(user_id: teacher.id)
      school_class = create(:school_class, school:, teacher_ids: [teacher.id])

      pair = described_class.all.with_teachers.first
      expect(pair).to eq([school_class, [nil]])
    end

    it 'ignores teachers not included in the current scope' do
      create(:school_class, teacher_ids: [teacher.id, second_teacher.id], school:)

      pair = described_class.none.with_teachers.first
      expect(pair).to be_nil
    end
  end

  describe '#with_teachers' do
    it 'returns the class teachers paired with their User instances' do
      school_class = create(:school_class, teacher_ids: [teacher.id, second_teacher.id], school:)
      school_class_with_teachers = school_class.with_teachers

      expect(school_class_with_teachers).to eq([school_class, [teacher, second_teacher]])
    end

    it 'skips user if the teacher has no profile account' do
      stub_user_info_api_for_unknown_users(user_id: teacher.id)
      stub_user_info_api_for(second_teacher)

      school_class = create(:school_class, school:, teacher_ids: [teacher.id, second_teacher.id])
      school_class_with_teachers = school_class.with_teachers

      expect(school_class_with_teachers).to eq([school_class, [second_teacher]])
    end
  end

  describe '#teacher_ids' do
    it 'returns an array of teacher ids' do
      school_class = create(:school_class, teacher_ids: [teacher.id, second_teacher.id], school:)
      expect(school_class.teacher_ids).to eq([teacher.id, second_teacher.id])
    end
  end

  describe '#assign_class_code' do
    it 'assigns a class code if not already present' do
      school_class = build(:school_class, code: nil, school:)
      school_class.assign_class_code
      expect(school_class.code).to match(/\d\d-\d\d-\d\d/)
    end

    it 'does not assign a class code if already present' do
      school_class = build(:school_class, code: '12-34-56', school:)
      school_class.assign_class_code
      expect(school_class.code).to eq('12-34-56')
    end

    it 'retries 5 times if the school code is not unique within the school' do
      school_class = create(:school_class, code: '12-34-56', school:)
      allow(ForEducationCodeGenerator).to receive(:generate).and_return(*([school_class.code] * 4), '00-00-00')
      another_school_class = create(:school_class, school: school_class.school, code: nil)
      another_school_class.assign_class_code
      expect(another_school_class.code).to eq('00-00-00')
    end

    it 'raises adds error if unique code cannot be generated in 5 retries' do
      school_class = create(:school_class, code: '12-34-56', school:)
      allow(ForEducationCodeGenerator).to receive(:generate).and_return(*([school_class.code] * 5))
      another_school_class = build(:school_class, school: school_class.school, code: nil)
      another_school_class.assign_class_code
      expect(another_school_class.errors[:code]).to include('could not be generated')
    end

    it 'does not add error if class code shared by class from another school' do
      school_class = create(:school_class, code: '12-34-56', school:)
      allow(ForEducationCodeGenerator).to receive(:generate).and_return(school_class.code)
      another_school_class = build(:school_class, school: build(:school), code: nil)
      another_school_class.assign_class_code
      expect(another_school_class.errors[:code]).to be_empty
    end
  end

  describe '#assign_join_code' do
    it 'assigns a join code if not already present' do
      school_class = build(:school_class, join_code: nil, school:)
      school_class.assign_join_code
      expect(school_class.join_code).to match(JoinCodeGenerator::FORMAT_REGEX)
    end

    it 'does not assign a join code if already present' do
      school_class = build(:school_class, join_code: 'B123-C456', school:)
      school_class.assign_join_code
      expect(school_class.join_code).to eq('B123-C456')
    end

    it 'retries until a unique join code is found' do
      create(:school_class, join_code: 'B123-C456', school:)
      allow(JoinCodeGenerator).to receive(:generate).and_return('B123-C456', 'B123-C456', 'C789-D012')

      new_class = build(:school_class, join_code: nil, school:)
      new_class.assign_join_code

      expect(new_class.join_code).to eq('C789-D012')
      expect(JoinCodeGenerator).to have_received(:generate).exactly(3).times
    end

    it 'adds an error if a unique join code cannot be generated in 5 retries' do
      create(:school_class, join_code: 'B123-C456', school:)
      allow(JoinCodeGenerator).to receive(:generate).and_return(*(['B123-C456'] * 5))

      new_class = build(:school_class, join_code: nil, school:)
      new_class.assign_join_code

      expect(new_class.errors[:join_code]).to include('could not be generated')
    end
  end

  describe '#regenerate_join_code!' do
    it 'generates a new join code' do
      school_class = create(:school_class, teacher_ids: [teacher.id], school:)
      old_join_code = school_class.join_code
      school_class.regenerate_join_code!
      expect(school_class.join_code).not_to eq(old_join_code)
      expect(school_class.join_code).to match(JoinCodeGenerator::FORMAT_REGEX)
    end

    it 'persists the new join code' do
      school_class = create(:school_class, teacher_ids: [teacher.id], school:)
      school_class.regenerate_join_code!
      expect(school_class.reload.join_code).to match(JoinCodeGenerator::FORMAT_REGEX)
    end

    it 'retries on a unique-index race against another writer' do
      school_class = create(:school_class, teacher_ids: [teacher.id], school:)
      # Simulate a TOCTOU race: the in-memory uniqueness checks pass (the
      # competing writer hasn't committed yet), but the DB unique index
      # rejects the first save attempt.
      call_count = 0
      allow(school_class).to receive(:save!).and_wrap_original do |original, *args|
        call_count += 1
        raise ActiveRecord::RecordNotUnique, 'duplicate key' if call_count == 1

        original.call(*args)
      end
      allow(JoinCodeGenerator).to receive(:generate).and_return('Y888-Y888', 'W999-W999')

      school_class.regenerate_join_code!

      expect(school_class.reload.join_code).to eq('W999-W999')
    end
  end

  describe 'join_code validations' do
    subject(:school_class) { build(:school_class, teacher_ids: [teacher.id, second_teacher.id], school:) }

    it 'assigns join code before validating' do
      school_class.join_code = nil
      school_class.valid?
      expect(school_class.join_code).to match(JoinCodeGenerator::FORMAT_REGEX)
    end

    it 'requires a globally unique join code' do
      school_class.save!
      other_school = create(:school)
      school_class_with_duplicate = build(:school_class, school: other_school, join_code: school_class.join_code)
      school_class_with_duplicate.valid?
      expect(school_class_with_duplicate.errors[:join_code]).to include('has already been taken')
    end

    it 'requires a valid join code format' do
      school_class.join_code = 'invalid'
      expect(school_class).not_to be_valid
    end

    it 'accepts a valid join code format' do
      school_class.join_code = 'B123-C456'
      expect(school_class).to be_valid
    end

    it 'allows the join code to be changed' do
      school_class.join_code = 'B123-C456'
      school_class.save!
      school_class.join_code = 'C789-D012'
      expect(school_class).to be_valid
    end
  end

  describe '#submitted_projects_count' do
    it 'returns 0 if there are no lessons' do
      school_class = create(:school_class, teacher_ids: [teacher.id], school:)
      expect(school_class.submitted_projects_count).to eq(0)
    end

    it 'returns the sum of submitted counts from all lessons' do
      school_class = create(:school_class, teacher_ids: [teacher.id], school:)

      create(:lesson, school_class:, user_id: teacher.id, submitted_projects_count: 5)
      create(:lesson, school_class:, user_id: teacher.id, submitted_projects_count: 3)

      expect(school_class.submitted_projects_count).to eq(8)
    end
  end

  describe '#destroy' do
    it 'can be destroyed when it has an archived class teacher' do
      other_teacher = create(:teacher, school:)
      school_class = create(:school_class, teacher_ids: [teacher.id, other_teacher.id], school:)
      ClassTeacher.find_by(school_class:, teacher_id: other_teacher.id).archive!

      # Reload so the teachers association isn't cached from the factory
      described_class.find(school_class.id).destroy!

      expect(ClassTeacher.unscoped.where(school_class_id: school_class.id)).to be_empty
    end
  end

  describe 'auditing' do
    subject(:school_class) { create(:school_class, teacher_ids: [teacher.id], school:) }

    it 'enables auditing' do
      expect(school_class.versions.length).to(eq(1))
    end
  end

  describe 'salesforce sync' do
    around do |example|
      ClimateControl.modify(SALESFORCE_ENABLED: 'true') { example.run }
    end

    it 'enqueues Salesforce::SchoolClassSyncJob on create' do
      expect { create(:school_class, teacher_ids: [teacher.id], school:) }
        .to have_enqueued_job(Salesforce::SchoolClassSyncJob).at_least(:once)
    end

    it 'enqueues Salesforce::SchoolClassSyncJob on update' do
      school_class = create(:school_class, teacher_ids: [teacher.id], school:)
      expect { school_class.update!(name: 'Updated class name') }
        .to have_enqueued_job(Salesforce::SchoolClassSyncJob)
    end

    context 'when SALESFORCE_ENABLED is false' do
      around do |example|
        ClimateControl.modify(SALESFORCE_ENABLED: 'false') { example.run }
      end

      it 'does not enqueue Salesforce::SchoolClassSyncJob on create' do
        expect { create(:school_class, teacher_ids: [teacher.id], school:) }
          .not_to have_enqueued_job(Salesforce::SchoolClassSyncJob)
      end
    end
  end
end
