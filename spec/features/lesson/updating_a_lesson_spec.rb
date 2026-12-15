# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Updating a lesson', type: :request do
  let(:headers) { { Authorization: UserProfileMock::TOKEN } }
  let(:params) do
    {
      lesson: {
        name: 'New Name'
      }
    }
  end
  let!(:lesson) { create(:lesson, name: 'Test Lesson', user_id: owner.id) }
  let(:teacher) { create(:teacher, school:) }
  let(:school) { create(:verified_school) }
  let(:owner) { create(:owner, school:, name: 'School Owner') }

  before do
    authenticated_in_hydra_as(owner)
    stub_user_info_api_for(teacher)
  end

  it 'responds 200 OK' do
    put("/api/lessons/#{lesson.id}", headers:, params:)
    expect(response).to have_http_status(:ok)
  end

  it 'responds with the lesson JSON' do
    put("/api/lessons/#{lesson.id}", headers:, params:)
    data = JSON.parse(response.body, symbolize_names: true)

    expect(data[:name]).to eq('New Name')
  end

  it 'responds with the user JSON' do
    put("/api/lessons/#{lesson.id}", headers:, params:)
    data = JSON.parse(response.body, symbolize_names: true)

    expect(data[:user_name]).to eq('School Owner')
  end

  it 'responds 422 Unprocessable Entity when params are invalid' do
    put("/api/lessons/#{lesson.id}", headers:, params: { lesson: { name: ' ' } })
    expect(response).to have_http_status(:unprocessable_content)
  end

  it 'responds with a useful error message when params are invalid' do
    put("/api/lessons/#{lesson.id}", headers:, params: { lesson: { name: ' ' } })
    expect(response.parsed_body['error']).to eq("Error updating lesson: Name can't be blank")
  end

  it 'responds 401 Unauthorized when no token is given' do
    put("/api/lessons/#{lesson.id}", params:)
    expect(response).to have_http_status(:unauthorized)
  end

  it "responds 403 Forbidden when the user is not the lesson's owner" do
    lesson.update!(user_id: SecureRandom.uuid)

    put("/api/lessons/#{lesson.id}", headers:, params:)
    expect(response).to have_http_status(:forbidden)
  end

  context 'when the lesson is associated with a school (library)' do
    let!(:lesson) { create(:lesson, school:, name: 'Test Lesson', visibility: 'teachers', user_id: teacher.id) }

    before do
      lesson
    end

    it 'responds 200 OK when the user is a school-owner' do
      put("/api/lessons/#{lesson.id}", headers:, params:)
      expect(response).to have_http_status(:ok)
    end

    it 'responds 200 OK when assigning the lesson to a school class' do
      authenticated_in_hydra_as(teacher)
      school_class = create(:school_class, school:, teacher_ids: [teacher.id])

      new_params = { lesson: params[:lesson].merge(school_class_id: school_class.id) }
      put("/api/lessons/#{lesson.id}", headers:, params: new_params)

      expect(response).to have_http_status(:ok)
    end

    it "responds 403 Forbidden when the user a school-owner but visibility is 'private'" do
      lesson.update!(visibility: 'private')

      put("/api/lessons/#{lesson.id}", headers:, params:)
      expect(response).to have_http_status(:forbidden)
    end

    it 'responds 403 Forbidden when the user is another school-teacher in the school' do
      teacher = create(:teacher, school:)
      authenticated_in_hydra_as(teacher)

      put("/api/lessons/#{lesson.id}", headers:, params:)
      expect(response).to have_http_status(:forbidden)
    end

    it 'responds 403 Forbidden when the user is a school-student' do
      student = create(:student, school:)
      authenticated_in_hydra_as(student)

      put("/api/lessons/#{lesson.id}", headers:, params:)
      expect(response).to have_http_status(:forbidden)
    end
  end

  context 'when the lesson is associated with a school class' do
    let(:school) { create(:school) }
    let(:school_class) { create(:school_class, teacher_ids: [teacher.id], school:) }
    let!(:lesson) { create(:lesson, school_class:, name: 'Test Lesson', visibility: 'students', user_id: teacher.id) }

    before do
      authenticated_in_hydra_as(teacher)
    end

    it 'responds 200 OK when the user is a school-owner' do
      put("/api/lessons/#{lesson.id}", headers:, params:)
      expect(response).to have_http_status(:ok)
    end

    it 'does not allow re-assigning the lesson to a different class' do
      school = create(:school, id: SecureRandom.uuid)
      teacher = create(:teacher, school:)
      school_class = create(:school_class, school:, teacher_ids: [teacher.id])

      new_params = { lesson: params[:lesson].merge(school_class_id: school_class.id) }
      put("/api/lessons/#{lesson.id}", headers:, params: new_params)
      expect(response).to have_http_status(:ok)

      lesson.reload
      expect(lesson.school_class_id).not_to eq(school_class.id)
    end

    context "when changing visibility to 'students'" do
      let!(:lesson) { create(:lesson, school_class:, name: 'Test Lesson', visibility: 'teachers', user_id: teacher.id) }
      let(:params) { { lesson: { visibility: 'students' } } }

      it 'records a project made visible event' do
        put("/api/lessons/#{lesson.id}", headers:, params:)

        expect(Event.last).to have_attributes(
          name: 'Project - Made visible',
          user_id: teacher.id,
          properties: {
            'school_id' => school.id,
            'class_id' => school_class.id,
            'lesson_id' => lesson.id,
            'project_type' => Project::Types::PYTHON,
            'user_role' => 'educator'
          },
          time: be_within(1.second).of(Time.current)
        )
      end
    end
  end

  context "when the lesson's teacher has been removed from the school" do
    let(:school) { create(:school) }
    let(:co_teacher) { create(:teacher, school:) }
    let(:student) { create(:student, school:) }
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id, co_teacher.id]) }
    let!(:lesson) { create(:lesson, school_class:, name: 'Test Lesson', visibility: 'students', user_id: teacher.id) }
    let!(:student_project) { create(:project, school:, remixed_from_id: lesson.project.id, user_id: student.id) }
    let(:whole_lesson) { JSON.parse(lesson.to_json).slice('id', 'name', 'description', 'visibility', 'school_id', 'school_class_id', 'user_id') }

    before do
      lesson.project.update!(school:)
      create(:class_student, school_class:, student_id: student.id)
      SchoolTeacher::Remove.call(school:, teacher_id: teacher.id)
    end

    it 'responds 200 OK when the school owner renames it' do
      put("/api/lessons/#{lesson.id}", headers:, params:)
      expect(response).to have_http_status(:ok)
    end

    it 'renames the starter project and the student copies' do
      put("/api/lessons/#{lesson.id}", headers:, params:)
      expect([lesson.project.reload.name, student_project.reload.name]).to all(eq('New Name'))
    end

    it 'responds 200 OK when a remaining class teacher renames it' do
      authenticated_in_hydra_as(co_teacher)
      put("/api/lessons/#{lesson.id}", headers:, params:)
      expect(response).to have_http_status(:ok)
    end

    it 'responds 200 OK when the school owner hides it by sending the whole lesson' do
      put("/api/lessons/#{lesson.id}", headers:, params: { lesson: whole_lesson.merge('visibility' => 'teachers') })

      expect(response).to have_http_status(:ok)
      expect(lesson.reload.visibility).to eq('teachers')
    end

    it 'responds 200 OK when a remaining class teacher shows it to students by sending the whole lesson' do
      lesson.update!(visibility: 'teachers')
      authenticated_in_hydra_as(co_teacher)
      put("/api/lessons/#{lesson.id}", headers:, params: { lesson: whole_lesson.merge('visibility' => 'students') })

      expect(response).to have_http_status(:ok)
      expect(lesson.reload.visibility).to eq('students')
    end

    it "responds 422 with the failing record's error and saves nothing when a student copy is invalid" do
      student_project.update_column(:project_type, 'invalid') # rubocop:disable Rails/SkipsModelValidations
      put("/api/lessons/#{lesson.id}", headers:, params:)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body['error']).to eq('Error updating lesson: Project: Project type is not included in the list')
      expect([lesson.reload.name, lesson.project.reload.name]).to all(eq('Test Lesson'))
    end
  end
end
