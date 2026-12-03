# frozen_string_literal: true

namespace :safeguarding_flags do
  desc 'Print the profile-cli commands to remove safeguarding flags for roles archived in the previous calendar week'
  task :removals_for_previous_week, %i[weeks_ago] => :environment do |_task, args|
    number_of_weeks = args[:weeks_ago]&.to_i || 1
    start_week = Time.zone.now.beginning_of_week(:monday) - (number_of_weeks * 1.week)
    start_of_this_week = Time.zone.now.beginning_of_week(:monday)

    roles = Role.unscope(where: :archived_at)
                .where(role: %i[teacher owner])
                .where(archived_at: start_week...(start_of_this_week))
                .order(:archived_at)

    emails_by_user_id = UserInfoApiClient.fetch_by_ids(roles.map(&:user_id).uniq)
                                         .to_h { |user| [user[:id], user[:email]] }

    puts "Found #{roles.count} roles archived in the previous week (#{start_week.to_date} to #{start_of_this_week.to_date})"

    roles.each do |role|
      email = emails_by_user_id[role.user_id]
      puts "No email found for user_id #{role.user_id}" if email.blank?

      flag_name = ProfileApiClient::SAFEGUARDING_FLAGS.fetch(role.role.to_sym)
      puts "node profile-cli remove-safeguarding-flag #{email} #{flag_name}"
    end
  end
end
