# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_21_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  create_table "active_storage_attachments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.uuid "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "ai_hints", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.string "status", default: "pending", null: false
    t.jsonb "input"
    t.text "hint"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_ai_hints_on_user_id"
  end

  create_table "app_settings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "key", null: false
    t.string "value", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_app_settings_on_key", unique: true
  end

  create_table "class_students", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "school_class_id", null: false
    t.uuid "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["school_class_id", "student_id"], name: "index_class_students_on_school_class_id_and_student_id", unique: true
    t.index ["school_class_id"], name: "index_class_students_on_school_class_id"
    t.index ["student_id"], name: "index_class_students_on_student_id"
  end

  create_table "class_teachers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "school_class_id", null: false
    t.uuid "teacher_id", null: false
    t.datetime "updated_at", null: false
    t.datetime "archived_at"
    t.index ["school_class_id", "teacher_id"], name: "index_class_teachers_on_school_class_id_and_teacher_id", unique: true
    t.index ["school_class_id"], name: "index_class_teachers_on_school_class_id"
    t.index ["teacher_id"], name: "index_class_teachers_on_teacher_id"
  end

  create_table "components", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "content"
    t.datetime "created_at", null: false
    t.boolean "default", default: false, null: false
    t.string "extension", null: false
    t.string "name", null: false
    t.uuid "project_id"
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_components_on_project_id"
  end

  create_table "events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.jsonb "properties"
    t.datetime "time", null: false
    t.uuid "user_id"
  end

  create_table "feedback", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.datetime "read_at"
    t.uuid "school_project_id"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["school_project_id"], name: "index_feedback_on_school_project_id"
  end

  create_table "flipper_features", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "key", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_flipper_features_on_key", unique: true
  end

  create_table "flipper_gates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "feature_key", null: false
    t.string "key", null: false
    t.datetime "updated_at", null: false
    t.text "value"
    t.index ["feature_key", "key", "value"], name: "index_flipper_gates_on_feature_key_and_key_and_value", unique: true
  end

  create_table "good_job_batches", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "callback_priority"
    t.text "callback_queue_name"
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "discarded_at"
    t.datetime "enqueued_at"
    t.datetime "finished_at"
    t.datetime "jobs_finished_at"
    t.text "on_discard"
    t.text "on_finish"
    t.text "on_success"
    t.jsonb "serialized_properties"
    t.datetime "updated_at", null: false
    t.index ["created_at", "id"], name: "index_good_job_batches_on_created_at_and_id", order: :desc
    t.index ["finished_at"], name: "index_good_job_batches_on_finished_at", where: "(finished_at IS NOT NULL)"
  end

  create_table "good_job_concurrency_claims", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "job_id", null: false
    t.uuid "locked_by_id"
    t.integer "state", limit: 2, null: false
    t.text "key", null: false
    t.index ["job_id"], name: "index_good_job_concurrency_claims_on_job_id"
    t.index ["key", "job_id"], name: "index_good_job_concurrency_claims_on_key_and_job_id", unique: true
    t.index ["key", "state", "created_at"], name: "index_good_job_concurrency_claims_for_promotion"
    t.index ["locked_by_id"], name: "index_good_job_concurrency_claims_on_locked_by_id", where: "(locked_by_id IS NOT NULL)"
  end

  create_table "good_job_executions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "active_job_id", null: false
    t.string "concurrency_key"
    t.datetime "created_at", null: false
    t.interval "duration"
    t.text "error"
    t.text "error_backtrace", array: true
    t.integer "error_event", limit: 2
    t.datetime "finished_at"
    t.text "job_class"
    t.uuid "process_id"
    t.text "queue_name"
    t.datetime "scheduled_at"
    t.jsonb "serialized_params"
    t.datetime "updated_at", null: false
    t.index ["active_job_id", "created_at"], name: "index_good_job_executions_on_active_job_id_and_created_at"
    t.index ["concurrency_key"], name: "index_good_job_executions_on_concurrency_key"
    t.index ["created_at"], name: "index_good_job_executions_on_created_at"
    t.index ["process_id", "created_at"], name: "index_good_job_executions_on_process_id_and_created_at"
    t.index ["scheduled_at"], name: "index_good_job_executions_on_scheduled_at"
  end

  create_table "good_job_processes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "lock_type", limit: 2
    t.jsonb "state"
    t.datetime "updated_at", null: false
  end

  create_table "good_job_settings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "key"
    t.datetime "updated_at", null: false
    t.jsonb "value"
    t.index ["key"], name: "index_good_job_settings_on_key", unique: true
  end

  create_table "good_jobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "active_job_id"
    t.uuid "batch_callback_id"
    t.uuid "batch_id"
    t.text "concurrency_key"
    t.datetime "created_at", null: false
    t.datetime "cron_at"
    t.text "cron_key"
    t.text "error"
    t.integer "error_event", limit: 2
    t.integer "executions_count"
    t.datetime "finished_at"
    t.boolean "is_discrete"
    t.text "job_class"
    t.text "labels", array: true
    t.datetime "locked_at"
    t.uuid "locked_by_id"
    t.datetime "performed_at"
    t.integer "priority"
    t.text "queue_name"
    t.uuid "retried_good_job_id"
    t.datetime "scheduled_at"
    t.jsonb "serialized_params"
    t.datetime "updated_at", null: false
    t.integer "lock_type", limit: 2
    t.index ["active_job_id", "created_at"], name: "index_good_jobs_on_active_job_id_and_created_at"
    t.index ["batch_callback_id"], name: "index_good_jobs_on_batch_callback_id", where: "(batch_callback_id IS NOT NULL)"
    t.index ["batch_callback_id"], name: "index_good_jobs_on_batch_callback_id_unfinished", where: "((batch_callback_id IS NOT NULL) AND (finished_at IS NULL))"
    t.index ["batch_id"], name: "index_good_jobs_on_batch_id", where: "(batch_id IS NOT NULL)"
    t.index ["batch_id"], name: "index_good_jobs_on_batch_id_unfinished", where: "((batch_id IS NOT NULL) AND (finished_at IS NULL))"
    t.index ["concurrency_key", "created_at"], name: "index_good_jobs_on_concurrency_key_and_created_at"
    t.index ["concurrency_key"], name: "index_good_jobs_on_concurrency_key_when_unfinished", where: "(finished_at IS NULL)"
    t.index ["created_at"], name: "index_good_jobs_on_created_at"
    t.index ["cron_key", "created_at"], name: "index_good_jobs_on_cron_key_and_created_at_cond", where: "(cron_key IS NOT NULL)"
    t.index ["cron_key", "cron_at"], name: "index_good_jobs_on_cron_key_and_cron_at_cond", unique: true, order: { cron_at: "DESC NULLS LAST" }, where: "(cron_key IS NOT NULL)"
    t.index ["finished_at"], name: "index_good_jobs_jobs_on_finished_at_only", where: "(finished_at IS NOT NULL)"
    t.index ["finished_at"], name: "index_good_jobs_on_discarded", order: :desc, where: "((finished_at IS NOT NULL) AND (error IS NOT NULL))"
    t.index ["id"], name: "index_good_jobs_on_unfinished_or_errored", where: "((finished_at IS NULL) OR (error IS NOT NULL))"
    t.index ["job_class", "finished_at"], name: "index_good_jobs_on_discarded_job_class", where: "((finished_at IS NOT NULL) AND (error IS NOT NULL))"
    t.index ["job_class"], name: "index_good_jobs_on_job_class"
    t.index ["labels"], name: "index_good_jobs_on_labels", where: "(labels IS NOT NULL)", using: :gin
    t.index ["locked_by_id"], name: "index_good_jobs_on_locked_by_id", where: "(locked_by_id IS NOT NULL)"
    t.index ["priority", "created_at"], name: "index_good_job_jobs_for_candidate_lookup", where: "(finished_at IS NULL)"
    t.index ["priority", "scheduled_at", "id"], name: "index_good_jobs_for_candidate_dequeue_unlocked", where: "((finished_at IS NULL) AND (locked_by_id IS NULL))"
    t.index ["priority", "scheduled_at", "id"], name: "index_good_jobs_on_priority_scheduled_at_unfinished", where: "(finished_at IS NULL)"
    t.index ["queue_name", "priority", "created_at"], name: "index_good_jobs_dequeue_by_queue", where: "((finished_at IS NULL) AND (locked_by_id IS NULL))"
    t.index ["queue_name", "priority", "scheduled_at"], name: "index_good_jobs_dequeue_by_queue_scheduled_at", where: "((finished_at IS NULL) AND (locked_by_id IS NULL))"
    t.index ["queue_name", "scheduled_at", "id"], name: "index_good_jobs_on_queue_name_priority_scheduled_at_unfinished", where: "(finished_at IS NULL)"
    t.index ["queue_name"], name: "index_good_jobs_on_queue_name"
    t.index ["scheduled_at", "queue_name"], name: "index_good_jobs_on_scheduled_at_and_queue_name"
    t.index ["scheduled_at"], name: "index_good_jobs_on_scheduled_at", where: "(finished_at IS NULL)"
  end

  create_table "lessons", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "archived_at"
    t.uuid "copied_from_id"
    t.datetime "created_at", null: false
    t.string "description"
    t.datetime "due_date"
    t.string "name", null: false
    t.uuid "school_class_id"
    t.uuid "school_id"
    t.integer "submitted_projects_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.string "visibility", default: "teachers", null: false
    t.index ["archived_at"], name: "index_lessons_on_archived_at"
    t.index ["copied_from_id"], name: "index_lessons_on_copied_from_id"
    t.index ["name"], name: "index_lessons_on_name"
    t.index ["school_class_id"], name: "index_lessons_on_school_class_id"
    t.index ["school_id"], name: "index_lessons_on_school_id"
    t.index ["user_id"], name: "index_lessons_on_user_id"
    t.index ["visibility"], name: "index_lessons_on_visibility"
  end

  create_table "ownership_transfers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.string "email_address"
    t.uuid "nominated_user_id"
    t.uuid "requested_by_user_id"
    t.uuid "school_id", null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.boolean "admin_initiated", default: false, null: false
    t.index ["school_id"], name: "index_ownership_transfers_on_school_id"
    t.index ["school_id"], name: "index_ownership_transfers_on_school_id_when_pending", unique: true, where: "((status)::text = 'pending'::text)"
  end

  create_table "project_errors", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "error", null: false
    t.string "error_type"
    t.uuid "project_id"
    t.datetime "updated_at", null: false
    t.uuid "user_id"
    t.index ["project_id"], name: "index_project_errors_on_project_id"
  end

  create_table "projects", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "identifier", null: false
    t.jsonb "instruction_steps"
    t.text "instructions"
    t.uuid "lesson_id"
    t.string "locale"
    t.string "name"
    t.string "origin"
    t.string "project_type", default: "python", null: false
    t.string "remix_origin"
    t.uuid "remixed_from_id"
    t.uuid "school_id"
    t.uuid "source_project_id"
    t.datetime "updated_at", null: false
    t.uuid "user_id"
    t.index ["identifier", "locale"], name: "index_projects_on_identifier_and_locale", unique: true
    t.index ["identifier"], name: "index_projects_on_identifier"
    t.index ["lesson_id"], name: "index_projects_on_lesson_id"
    t.index ["remixed_from_id"], name: "index_projects_on_remixed_from_id"
    t.index ["school_id"], name: "index_projects_on_school_id"
    t.index ["source_project_id"], name: "index_projects_on_source_project_id"
  end

  create_table "roles", force: :cascade do |t|
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.integer "role"
    t.uuid "school_id"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["school_id"], name: "index_roles_on_school_id"
    t.index ["user_id", "school_id", "role"], name: "index_roles_on_user_id_and_school_id_and_role", unique: true
    t.index ["user_id"], name: "index_roles_on_user_id"
  end

  create_table "school_classes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "code"
    t.datetime "created_at", null: false
    t.string "description"
    t.string "import_id"
    t.integer "import_origin"
    t.string "join_code"
    t.string "name", null: false
    t.uuid "school_id", null: false
    t.datetime "updated_at", null: false
    t.index ["code", "school_id"], name: "index_school_classes_on_code_and_school_id", unique: true
    t.index ["join_code"], name: "index_school_classes_on_join_code", unique: true
    t.index ["school_id"], name: "index_school_classes_on_school_id"
  end

  create_table "school_email_domains", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "domain", null: false
    t.uuid "school_id", null: false
    t.datetime "updated_at", null: false
    t.index ["school_id", "domain"], name: "index_school_email_domains_on_school_id_and_domain", unique: true
    t.index ["school_id"], name: "index_school_email_domains_on_school_id"
  end

  create_table "school_import_results", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "job_id", null: false
    t.jsonb "results", default: {}, null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["job_id"], name: "index_school_import_results_on_job_id", unique: true
    t.index ["user_id"], name: "index_school_import_results_on_user_id"
  end

  create_table "school_project_transitions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "from_state", null: false
    t.text "metadata", default: "{}"
    t.boolean "most_recent", null: false
    t.uuid "school_project_id", null: false
    t.integer "sort_key", null: false
    t.string "to_state", null: false
    t.datetime "updated_at", null: false
    t.index ["school_project_id", "most_recent"], name: "index_school_project_transitions_parent_most_recent", unique: true, where: "most_recent"
    t.index ["school_project_id", "sort_key"], name: "index_school_project_transitions_parent_sort", unique: true
  end

  create_table "school_projects", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "finished", default: false
    t.uuid "project_id", null: false
    t.uuid "school_id"
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_school_projects_on_project_id"
    t.index ["school_id"], name: "index_school_projects_on_school_id"
  end

  create_table "schools", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "address_line_1", null: false
    t.string "address_line_2"
    t.string "administrative_area"
    t.datetime "archived_at"
    t.string "code"
    t.string "country_code", null: false
    t.datetime "created_at", null: false
    t.boolean "creator_agree_authority"
    t.boolean "creator_agree_responsible_safeguarding", default: true
    t.boolean "creator_agree_terms_and_conditions"
    t.boolean "creator_agree_to_ux_contact", default: false
    t.string "creator_department"
    t.uuid "creator_id"
    t.string "creator_role"
    t.string "district_name"
    t.string "district_nces_id"
    t.string "municipality", null: false
    t.string "name", null: false
    t.string "postal_code"
    t.string "reference"
    t.datetime "rejected_at"
    t.string "school_roll_number"
    t.datetime "updated_at", null: false
    t.integer "user_origin", default: 0
    t.datetime "verified_at"
    t.string "website", null: false
    t.index ["code"], name: "index_schools_on_code", unique: true
    t.index ["creator_id"], name: "index_schools_on_creator_id", unique: true, where: "((rejected_at IS NULL) AND (archived_at IS NULL))"
    t.index ["reference"], name: "index_schools_on_reference", unique: true, where: "((rejected_at IS NULL) AND (archived_at IS NULL))"
    t.index ["school_roll_number"], name: "index_schools_on_school_roll_number", unique: true, where: "((rejected_at IS NULL) AND (archived_at IS NULL))"
  end

  create_table "scratch_assets", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.uuid "project_id"
    t.datetime "updated_at", null: false
    t.uuid "uploaded_user_id"
    t.index ["filename"], name: "index_scratch_assets_on_global_filename", unique: true, where: "(project_id IS NULL)"
    t.index ["project_id", "uploaded_user_id", "filename"], name: "index_scratch_assets_on_project_uploaded_user_and_filename", unique: true, where: "(project_id IS NOT NULL)"
    t.index ["project_id"], name: "index_scratch_assets_on_project_id"
  end

  create_table "scratch_components", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.jsonb "content"
    t.datetime "created_at", null: false
    t.uuid "project_id", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_scratch_components_on_project_id", unique: true
  end

  create_table "teacher_invitations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.string "email_address"
    t.uuid "school_id", null: false
    t.datetime "updated_at", null: false
    t.index ["school_id"], name: "index_teacher_invitations_on_school_id"
  end

  create_table "user_jobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "good_job_batch_id"
    t.uuid "good_job_id"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["user_id", "good_job_id"], name: "index_user_jobs_on_user_id_and_good_job_id", unique: true
  end

  create_table "user_settings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.jsonb "settings", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_user_settings_on_user_id", unique: true
  end

  create_table "versions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.string "item_id", null: false
    t.string "item_type", null: false
    t.uuid "meta_project_id"
    t.uuid "meta_remixed_from_id"
    t.uuid "meta_school_id"
    t.string "meta_school_project_id"
    t.json "object_changes"
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "class_students", "school_classes"
  add_foreign_key "class_teachers", "school_classes"
  add_foreign_key "components", "projects"
  add_foreign_key "feedback", "school_projects"
  add_foreign_key "lessons", "lessons", column: "copied_from_id"
  add_foreign_key "lessons", "school_classes"
  add_foreign_key "lessons", "schools"
  add_foreign_key "ownership_transfers", "schools"
  add_foreign_key "project_errors", "projects"
  add_foreign_key "projects", "lessons"
  add_foreign_key "projects", "projects", column: "source_project_id", on_delete: :nullify
  add_foreign_key "projects", "schools"
  add_foreign_key "roles", "schools"
  add_foreign_key "school_classes", "schools"
  add_foreign_key "school_email_domains", "schools"
  add_foreign_key "school_project_transitions", "school_projects"
  add_foreign_key "school_projects", "projects"
  add_foreign_key "school_projects", "schools"
  add_foreign_key "scratch_assets", "projects"
  add_foreign_key "scratch_components", "projects"
  add_foreign_key "teacher_invitations", "schools"
end
