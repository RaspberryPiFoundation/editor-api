# frozen_string_literal: true

namespace :safeguarding_flags do
  desc 'Print the profile-cli commands to remove safeguarding flags for roles archived in the previous calendar week'
  task removals_for_previous_week: :environment do
    start_of_previous_week = Time.zone.now.beginning_of_week(:monday) - 1.week

    roles = Role.unscope(where: :archived_at)
                .where(role: %i[teacher owner])
                .where(archived_at: start_of_previous_week...(start_of_previous_week + 1.week))
                .order(:archived_at)

    emails_by_user_id = UserInfoApiClient.fetch_by_ids(roles.map(&:user_id).uniq)
                                         .to_h { |user| [user[:id], user[:email]] }

    puts "Found #{roles.count} roles archived in the previous week (#{start_of_previous_week.to_date} to #{(start_of_previous_week + 1.week).to_date})"

    roles.each do |role|
      email = emails_by_user_id[role.user_id]
      puts "No email found for user_id #{role.user_id}" if email.blank?

      flag_name = ProfileApiClient::SAFEGUARDING_FLAGS.fetch(role.role.to_sym)
      puts "node profile-cli remove-safeguarding-flag #{email} #{flag_name}"
    end
  end
end
