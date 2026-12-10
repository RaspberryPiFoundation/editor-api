# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Removing a school teacher', type: :request do
  include ActiveSupport::Testing::TimeHelpers

  before do
    authenticated_in_hydra_as(owner)
  end

  let(:headers) { { Authorization: UserProfileMock::TOKEN } }
  let(:school) { create(:school) }
  let(:owner) { create(:owner, school:) }
  let!(:teacher) { create(:teacher, school:) }
  let(:teacher_role) { Role.unscoped.teacher.find_by(user_id: teacher.id, school:) }

  it 'responds 204 No Content' do
    delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
    expect(response).to have_http_status(:no_content)
  end

  it 'sets archived_at on the teacher role' do
    freeze_time do
      delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
      expect(teacher_role.reload.archived_at).to eq(Time.zone.now)
    end
  end

  it "sets archived_at on the teacher's class teacher records" do
    school_class = create(:school_class, school:, teacher_ids: [teacher.id])

    freeze_time do
      delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
      class_teacher = ClassTeacher.unscoped.find_by(school_class:, teacher_id: teacher.id)
      expect(class_teacher.archived_at).to eq(Time.zone.now)
    end
  end

  context 'when archiving a class teacher record fails' do
    before do
      create(:school_class, school:, teacher_ids: [teacher.id])
      allow(Sentry).to receive(:capture_exception)
      allow_any_instance_of(ClassTeacher).to receive(:archive!).and_raise(ActiveRecord::RecordInvalid) # rubocop:disable RSpec/AnyInstance
    end

    it 'responds 500 Internal Server Error' do
      delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
      expect(response).to have_http_status(:internal_server_error)
    end

    it 'sends the exception to Sentry' do
      delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
      expect(Sentry).to have_received(:capture_exception).with(kind_of(ActiveRecord::RecordInvalid))
    end

    it 'does not archive the teacher role' do
      delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
      expect(teacher_role.archived_at).to be_nil
    end
  end

  it 'does not archive teacher roles for other teachers in the school' do
    other_teacher = create(:teacher, school:)
    delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
    expect(Role.teacher.find_by(user_id: other_teacher.id, school:)).to be_present
  end

  it 'does not archive the owner role' do
    delete("/api/schools/#{school.id}/teachers/#{owner.id}", headers:)
    expect(Role.owner.find_by(user_id: owner.id, school:)).to be_present
  end

  it 'responds 422 Unprocessable Content when removing a school owner' do
    create(:teacher_role, user_id: owner.id, school:)
    delete("/api/schools/#{school.id}/teachers/#{owner.id}", headers:)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it 'does not archive the teacher role of a school owner' do
    create(:teacher_role, user_id: owner.id, school:)
    delete("/api/schools/#{school.id}/teachers/#{owner.id}", headers:)
    expect(Role.teacher.find_by(user_id: owner.id, school:)).to be_present
  end

  it 'responds 404 Not Found when the user is not a teacher at the school' do
    delete("/api/schools/#{school.id}/teachers/#{SecureRandom.uuid}", headers:)
    expect(response).to have_http_status(:not_found)
  end

  it 'responds 404 Not Found when the teacher has already been removed' do
    teacher_role.archive!
    delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
    expect(response).to have_http_status(:not_found)
  end

  it 'responds 401 Unauthorized when no token is given' do
    delete "/api/schools/#{school.id}/teachers/#{teacher.id}"
    expect(response).to have_http_status(:unauthorized)
  end

  it 'responds 403 Forbidden when the user is a school-owner for a different school' do
    Role.teacher.find_by(user_id: teacher.id, school:).delete
    Role.owner.find_by(user_id: owner.id, school:).delete
    school.update!(id: SecureRandom.uuid)

    delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
    expect(response).to have_http_status(:forbidden)
  end

  it 'responds 403 Forbidden when the user is a school-teacher' do
    other_teacher = create(:teacher, school:)
    authenticated_in_hydra_as(other_teacher)

    delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
    expect(response).to have_http_status(:forbidden)
  end

  it 'responds 403 Forbidden when the user is a school-student' do
    student = create(:student, school:)
    authenticated_in_hydra_as(student)

    delete("/api/schools/#{school.id}/teachers/#{teacher.id}", headers:)
    expect(response).to have_http_status(:forbidden)
  end
end
