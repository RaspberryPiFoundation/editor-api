# frozen_string_literal: true

namespace :safeguarding_flags do
  desc <<~DESC
    Print the profile-cli commands to remove safeguarding flags for roles archived between the provided dates.

    rake safeguarding_flags:removals_for_previous_week[START_DATE,END_DATE]

    START_DATE - optional date, defaults to the Monday of the previous calendar week
    END_DATE   - optional date, defaults to START_DATE + 1 week
  DESC

  task :print_removals, %i[start_date end_date] => :environment do |_task, args|
    default_start_date = Time.zone.now.beginning_of_week(:monday) - 1.week
    default_end_date = default_start_date + 1.week

    start_date = args[:start_date] ? Date.parse(args[:start_date]) : default_start_date
    end_date = args[:end_date] ? Date.parse(args[:end_date]) : default_end_date

    roles = Role.unscope(where: :archived_at)
                .where(role: %i[teacher owner])
                .where(archived_at: start_date...end_date)
                .order(:archived_at)

    emails_by_user_id = UserInfoApiClient.fetch_by_ids(roles.map(&:user_id).uniq)
                                         .to_h { |user| [user[:id], user[:email]] }

    puts "Found #{roles.count} roles archived between (#{start_date.to_date} and #{end_date.to_date})"

    roles.each do |role|
      email = emails_by_user_id[role.user_id]
      puts "No email found for user_id #{role.user_id}" if email.blank?

      flag_name = ProfileApiClient::SAFEGUARDING_FLAGS.fetch(role.role.to_sym)
      puts "node profile-cli remove-safeguarding-flag #{email} #{flag_name}"
    end
  end
end
