# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Project update requests' do
  let(:headers) { { Authorization: UserProfileMock::TOKEN } }

  context 'when authed user is project creator' do
    let!(:project) { create(:project, :with_default_component, user_id: owner.id, locale: nil) }
    let!(:component) { create(:component, project:) }
    let(:default_component_params) do
      project.components.first.attributes.symbolize_keys.slice(
        :id,
        :name,
        :content,
        :extension
      )
    end
    let(:owner) { create(:owner, school:) }
    let(:school) { create(:school) }

    let(:params) do
      { project:
        {
          components: [
            default_component_params,
            { id: component.id, name: 'updated', extension: 'py', content: 'updated component content' }
          ]
        } }
    end

    before do
      authenticated_in_hydra_as(owner)
    end

    it 'returns success response' do
      put("/api/projects/#{project.identifier}", params:, headers:)
      expect(response).to have_http_status(:ok)
    end

    it 'returns updated project json' do
      put("/api/projects/#{project.identifier}", params:, headers:)
      expect(response.body).to include('updated component content')
    end

    it 'calls update operation with the current user' do
      mock_response = instance_double(OperationResponse)
      allow(mock_response).to receive(:success?).and_return(true)
      allow(Project::Update).to receive(:call).and_return(mock_response)
      put("/api/projects/#{project.identifier}", params:, headers:)
      expect(Project::Update).to have_received(:call).with(
        a_hash_including(project:, current_user: owner)
      )
    end

    it 'does not set the project origin' do
      put("/api/projects/#{project.identifier}", params:, headers:)
      expect(project.reload.origin).to be_nil
    end

    context 'when no components specified' do
      let(:params) { { project: { name: 'updated project name' } } }

      it 'returns success response' do
        put("/api/projects/#{project.identifier}", params:, headers:)
        expect(response).to have_http_status(:ok)
      end

      it 'returns json with updated project name' do
        put("/api/projects/#{project.identifier}", params:, headers:)
        expect(response.body).to include('updated project name')
      end

      it 'returns json with previous project components' do
        put("/api/projects/#{project.identifier}", params:, headers:)
        expect(response.body).to include(project.components.first.attributes[:content].to_s)
      end
    end

    context 'when updated project has no components' do
      let(:params) { { project: { components: [] } } }

      it 'returns error response' do
        put("/api/projects/#{project.identifier}", params:, headers:)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'when project type and Scratch data are specified' do
      let(:params) do
        {
          project: {
            project_type: Project::Types::CODE_EDITOR_SCRATCH,
            scratch_component: { content: { targets: [] } }
          }
        }
      end

      it 'does not update the project type' do
        expect { put("/api/projects/#{project.identifier}", params:, headers:) }
          .not_to(change { project.reload.project_type })
      end

      it 'does not create a Scratch component' do
        put("/api/projects/#{project.identifier}", params:, headers:)

        expect(project.reload.scratch_component).to be_nil
      end
    end

    context 'when updated (non-school) project has instructions' do
      let(:params) { { project: { instructions: 'updated instructions' } } }

      it 'returns error response' do
        put("/api/projects/#{project.identifier}", params:, headers:)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  context 'when authed user is not creator' do
    let(:project) { create(:project, locale: nil) }
    let(:params) { { project: { components: [] } } }
    let(:school) { create(:school) }
    let(:owner) { create(:owner, school:) }

    before do
      authenticated_in_hydra_as(owner)
    end

    it 'returns forbidden response' do
      put("/api/projects/#{project.identifier}", params:, headers:)
      expect(response).to have_http_status(:forbidden)
    end
  end

  context 'when an Experience CS admin updates a Code Classroom Blocks project' do
    let(:experience_cs_admin) { create(:experience_cs_admin_user) }
    let!(:project) do
      create(
        :project,
        identifier: 'experience-cs-project',
        locale: 'fr',
        project_type: Project::Types::CODE_EDITOR_SCRATCH,
        user_id: nil
      )
    end
    let(:scratch_data) do
      {
        targets: [{ isStage: true, name: 'Scène' }],
        monitors: [],
        extensions: [],
        meta: { semver: '3.0.0' }
      }
    end
    let(:params) do
      {
        project: {
          name: 'Projet traduit',
          instructions: '<p>Instructions traduites</p>',
          project_type: Project::Types::CODE_EDITOR_SCRATCH,
          scratch_component: { content: scratch_data }
        }
      }
    end

    before do
      authenticated_in_hydra_as(experience_cs_admin)
    end

    it 'updates the locale-specific project and stores its Scratch data' do
      put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

      expect(response).to have_http_status(:ok)
      expect(project.reload).to have_attributes(
        name: 'Projet traduit',
        instructions: '<p>Instructions traduites</p>',
        project_type: Project::Types::CODE_EDITOR_SCRATCH
      )
      expect(project.scratch_component.content.to_h).to eq(scratch_data.deep_stringify_keys)
    end

    it 'updates an existing Scratch component without creating another one' do
      create(:scratch_component, project:)

      expect { put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json) }
        .not_to change(ScratchComponent, :count)
      expect(project.scratch_component.reload.content.to_h).to eq(scratch_data.deep_stringify_keys)
    end

    it 'sets the project origin to experience_cs' do
      put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

      expect(project.reload.origin).to eq(Project::Origins::EXPERIENCE_CS)
    end

    it 'sets the origin when overwriting an existing template project in the en locale' do
      project.update!(locale: 'en', origin: nil)

      put('/api/projects/experience-cs-project?locale=en', params:, headers:, as: :json)

      expect(project.reload.origin).to eq(Project::Origins::EXPERIENCE_CS)
    end

    it 'leaves the origin as experience_cs when re-syncing a project' do
      project.update!(origin: Project::Origins::EXPERIENCE_CS)

      put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

      expect(project.reload.origin).to eq(Project::Origins::EXPERIENCE_CS)
    end

    context 'when authenticated with the Experience CS service API key' do
      let(:headers) { { ExperienceCsServiceAuthenticator::HEADER => 'service-api-key' } }

      before do
        allow(Rails.configuration.x.experience_cs).to receive(:service_api_key).and_return('service-api-key')
      end

      it 'updates the public project' do
        put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

        expect(response).to have_http_status(:ok)
        expect(project.reload.project_type).to eq(Project::Types::CODE_EDITOR_SCRATCH)
      end

      it 'does not authorize updates to a school project' do
        project.update!(school: create(:school))

        put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

        expect(response).to have_http_status(:forbidden)
      end

      it 'does not authorize updates to a user-owned project' do
        project.update!(user_id: SecureRandom.uuid)

        put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

        expect(response).to have_http_status(:forbidden)
      end

      it 'does not authorize updates to a non-Scratch project' do
        project.update!(project_type: Project::Types::PYTHON)

        put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

        expect(response).to have_http_status(:forbidden)
      end

      it 'does not authorize changing the project to a non-Scratch type' do
        params[:project][:project_type] = Project::Types::PYTHON

        put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

        expect(response).to have_http_status(:forbidden)
      end

      it 'does not authorize assigning the project to a user' do
        params[:project][:user_id] = SecureRandom.uuid

        put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

        expect(response).to have_http_status(:forbidden)
      end

      it 'does not authorize assigning the project to a school' do
        params[:project][:school_id] = create(:school).id

        put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

        expect(response).to have_http_status(:forbidden)
      end

      it 'sets the project origin to experience_cs' do
        put('/api/projects/experience-cs-project?locale=fr', params:, headers:, as: :json)

        expect(project.reload.origin).to eq(Project::Origins::EXPERIENCE_CS)
      end
    end
  end

  context 'when authed user is a teacher' do
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id]) }
    let(:lesson) { create(:lesson, school:, school_class:, user_id: teacher.id) }
    let(:project) { create(:project, :with_instructions, school:, lesson:, locale: nil, user_id: teacher.id) }
    let(:params) { { project: { components: [], instructions: 'updated instructions' } } }
    let(:school) { create(:school) }
    let(:teacher) { create(:teacher, school:) }

    before do
      authenticated_in_hydra_as(teacher)
    end

    it 'returns success when instructions updated' do
      put("/api/projects/#{project.identifier}", params:, headers:)
      expect(response).to have_http_status(:ok)
    end

    it 'includes updated instructions in response' do
      put("/api/projects/#{project.identifier}", params:, headers:)
      expect(response.body).to include('updated instructions')
    end

    it 'saves and returns instructions in the instruction steps format' do
      params[:project][:instructions] = [{ markdown_content: 'step 1' }, { markdown_content: 'step 2' }]
      put("/api/projects/#{project.identifier}", params:, headers:)

      expect(project.reload.instructions).to eq([{ 'markdown_content' => 'step 1' }, { 'markdown_content' => 'step 2' }])
      expect(response.parsed_body['instructions']).to eq([{ 'markdown_content' => 'step 1' }, { 'markdown_content' => 'step 2' }])
    end
  end

  context 'when authed user is a teacher updating a class project' do
    let(:school) { create(:school) }
    let(:teacher) { create(:teacher, school:) }
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id]) }
    let(:lesson) { create(:lesson, school:, school_class:, user_id: teacher.id) }
    let(:project) { create(:project, school:, lesson:, locale: nil, user_id: teacher.id) }
    let(:params) { { project: { name: 'updated project name' } } }

    before do
      authenticated_in_hydra_as(teacher)
    end

    it 'records a project saved event' do
      put("/api/projects/#{project.identifier}", params:, headers:)

      expect(Event.last).to have_attributes(
        name: 'Project - Saved',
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

  context "when a school owner updates another teacher's class project" do
    let(:school) { create(:school) }
    let(:owner) { create(:owner, school:) }
    let(:teacher) { create(:teacher, school:) }
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id]) }
    let(:lesson) { create(:lesson, school:, school_class:, user_id: teacher.id, visibility: 'teachers') }
    let(:project) { create(:project, school:, lesson:, locale: nil, user_id: teacher.id) }
    let(:params) { { project: { name: 'updated by school owner' } } }

    before do
      authenticated_in_hydra_as(owner)
    end

    it 'updates the original project' do
      put("/api/projects/#{project.identifier}", params:, headers:)

      expect(response).to have_http_status(:ok)
      expect(project.reload.name).to eq('updated by school owner')
    end
  end

  context "when a remaining class teacher updates a removed teacher's starter project" do
    let(:school) { create(:school) }
    let(:teacher) { create(:teacher, school:) }
    let(:co_teacher) { create(:teacher, school:) }
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id, co_teacher.id]) }
    let(:lesson) { create(:lesson, school_class:, user_id: teacher.id, visibility: 'teachers') }
    let(:project) { lesson.project }
    let(:params) { { project: { name: 'updated by co-teacher' } } }

    before do
      project.update!(school:, locale: nil)
      SchoolTeacher::Remove.call(school:, teacher_id: teacher.id)
      authenticated_in_hydra_as(co_teacher)
    end

    it 'updates the starter project' do
      put("/api/projects/#{project.identifier}", params:, headers:)

      expect(response).to have_http_status(:ok)
      expect(project.reload.name).to eq('updated by co-teacher')
    end
  end

  context 'when authed user is a student and the project is remixed from a lesson project' do
    let(:teacher) { create(:teacher, school:) }
    let(:school_class) { create(:school_class, school:, teacher_ids: [teacher.id]) }
    let(:lesson) { create(:lesson, school:, school_class:, user_id: teacher.id, visibility: 'students') }
    let(:lesson_project) { create(:project, school:, locale: nil, user_id: teacher.id, lesson:) }
    let(:project) { create(:project, school:, locale: nil, user_id: student.id, remixed_from_id: lesson_project.id) }
    let(:params) { { project: { components: [] } } }
    let(:school) { create(:school) }
    let(:student) { create(:student, school:) }

    before do
      authenticated_in_hydra_as(student)
      create(:class_student, school_class:, student_id: student.id)
    end

    it 'returns success if instructions not updated' do
      put("/api/projects/#{project.identifier}", params:, headers:)
      expect(response).to have_http_status(:ok)
    end

    it 'ignores an attempt to update instructions' do
      params[:project][:instructions] = 'updated instructions'
      put("/api/projects/#{project.identifier}", params:, headers:)

      expect(response).to have_http_status(:ok)
      expect(project.reload.instructions).to be_nil
    end

    it 'records a project saved event' do
      put("/api/projects/#{project.identifier}", params:, headers:)

      expect(Event.last).to have_attributes(
        name: 'Project - Saved',
        user_id: student.id,
        properties: {
          'school_id' => school.id,
          'class_id' => school_class.id,
          'lesson_id' => lesson.id,
          'project_type' => Project::Types::PYTHON,
          'user_role' => 'student'
        },
        time: be_within(1.second).of(Time.current)
      )
    end
  end

  context 'when auth token is invalid' do
    let(:project) { create(:project) }

    before do
      unauthenticated_in_hydra
    end

    it 'returns unauthorized' do
      put("/api/projects/#{project.identifier}", headers:)

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
