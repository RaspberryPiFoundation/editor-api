# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SchoolTeacher::Remove, type: :unit do
  include ActiveSupport::Testing::TimeHelpers

  let(:school) { create(:school) }
  let(:teacher) { create(:teacher, school:) }
  let(:other_teacher) { create(:teacher, school:) }
  let(:teacher_id) { teacher.id }

  let!(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id, other_teacher.id]) }

  def teacher_role
    Role.unscoped.teacher.find_by(user_id: teacher.id, school:)
  end

  def class_teacher_for(user, klass = school_class)
    ClassTeacher.unscoped.find_by(teacher_id: user.id, school_class: klass)
  end

  it 'returns a successful operation response' do
    response = described_class.call(school:, teacher_id:)
    expect(response.success?).to be(true)
  end

  it 'archives the teacher role' do
    freeze_time do
      described_class.call(school:, teacher_id:)
      expect(teacher_role.archived_at).to eq(Time.zone.now)
    end
  end

  it "archives the teacher's class teacher records in the school" do
    other_class = create(:school_class, school:, teacher_ids: [teacher.id])

    freeze_time do
      described_class.call(school:, teacher_id:)
      expect([class_teacher_for(teacher), class_teacher_for(teacher, other_class)].map(&:archived_at))
        .to all(eq(Time.zone.now))
    end
  end

  it 'does not archive class teacher records for other teachers' do
    described_class.call(school:, teacher_id:)
    expect(class_teacher_for(other_teacher).archived_at).to be_nil
  end

  it 'does not archive the role of other teachers' do
    described_class.call(school:, teacher_id:)
    expect(Role.teacher.find_by(user_id: other_teacher.id, school:)).to be_present
  end

  it 'keeps the school class' do
    described_class.call(school:, teacher_id:)
    expect(SchoolClass.exists?(school_class.id)).to be(true)
  end

  it 'removes the teacher from the school class teachers' do
    described_class.call(school:, teacher_id:)
    expect(school_class.reload.teachers.map(&:teacher_id)).to eq([other_teacher.id])
  end

  context 'when the teacher is also a school owner' do
    before { create(:owner_role, user_id: teacher.id, school:) }

    it 'returns an error' do
      response = described_class.call(school:, teacher_id:)
      expect(response[:error]).to eq('A school owner cannot be removed as a teacher')
    end

    it 'does not archive the teacher role' do
      described_class.call(school:, teacher_id:)
      expect(teacher_role.archived_at).to be_nil
    end

    it 'does not archive their class teacher records' do
      described_class.call(school:, teacher_id:)
      expect(class_teacher_for(teacher).archived_at).to be_nil
    end
  end

  context 'when the user is not a teacher at the school' do
    let(:teacher_id) { SecureRandom.uuid }

    it 'raises ActiveRecord::RecordNotFound' do
      expect { described_class.call(school:, teacher_id:) }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  context 'when archiving a class teacher record fails' do
    before do
      allow_any_instance_of(ClassTeacher).to receive(:archive!).and_raise(ActiveRecord::RecordInvalid) # rubocop:disable RSpec/AnyInstance
    end

    it 'raises the error' do
      expect { described_class.call(school:, teacher_id:) }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it 'does not archive the teacher role' do
      expect { described_class.call(school:, teacher_id:) }.to raise_error(ActiveRecord::RecordInvalid)
      expect(teacher_role.archived_at).to be_nil
    end
  end
end
