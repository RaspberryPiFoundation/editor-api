# frozen_string_literal: true

class User
  include ActiveModel::Serialization
  include ActiveModel::Model
  include Flipper::Identifier

  EXPERIENCE_CS_SERVICE_ACCOUNT_ID = '00000000-0000-0000-0000-000000000000'

  ATTRIBUTES = %w[
    country
    country_code
    email
    email_verified
    expires_at
    id
    name
    nickname
    picture
    postcode
    profile
    refresh_token
    school_id
    token
    username
    roles
    sso_providers
    sub
  ].freeze

  attr_accessor(*ATTRIBUTES)

  def attributes
    ATTRIBUTES.index_with { |_k| nil }
  end

  def schools
    School.joins(:roles).merge(Role.where(user_id: id)).distinct
  end

  def school_roles(school)
    Role.where(school:, user_id: id).map(&:role)
  end

  def school_owner?(school)
    Role.owner.find_by(school:, user_id: id)
  end

  def school_teacher?(school)
    Role.teacher.find_by(school:, user_id: id)
  end

  def school_student?(school)
    Role.student.find_by(school:, user_id: id)
  end

  def student?
    Role.student.exists?(user_id: id)
  end

  def teacher_or_owner?
    Role.exists?(user_id: id, role: %i[teacher owner])
  end

  def school_id
    @school_id if student_account_type?
  end

  def student_account_type?
    sub.to_s.starts_with?('student:')
  end

  def admin?
    parsed_roles.include?('editor-admin')
  end

  def experience_cs_admin?
    parsed_roles.include?('experience-cs-admin')
  end

  def experience_cs_service_account?
    id == EXPERIENCE_CS_SERVICE_ACCOUNT_ID
  end

  def parsed_roles
    roles&.to_s&.split(',')&.map(&:strip) || []
  end

  def ==(other)
    id == other.id
  end

  def self.where(id:)
    from_userinfo(ids: id)
  end

  def self.from_userinfo(ids:)
    user_ids = Array(ids)

    UserInfoApiClient.fetch_by_ids(user_ids).map do |info|
      info = info.stringify_keys
      args = info.slice(*ATTRIBUTES)

      new(args)
    end
  end

  def self.from_omniauth(auth = nil)
    return nil unless auth

    from_auth(auth)
  end

  def self.from_auth(auth)
    return nil unless auth

    args = auth.extra.raw_info.to_h.slice(*ATTRIBUTES)
    args['id'] = auth.uid
    args['token'] = auth.credentials&.token
    args['refresh_token'] = auth.credentials&.refresh_token
    args['expires_at'] = Time.current.to_i + auth.credentials.expires_in if auth.credentials&.expires_in

    new(args)
  end

  def self.from_token(token:)
    return nil if token.blank?

    auth = HydraPublicApiClient.fetch_oauth_user(token:)
    return nil if auth.blank?

    auth = auth.stringify_keys
    args = auth.slice(*ATTRIBUTES)

    args['id'] ||= auth['sub'].sub('student:', '')
    args['token'] = token

    new(args)
  end
end
