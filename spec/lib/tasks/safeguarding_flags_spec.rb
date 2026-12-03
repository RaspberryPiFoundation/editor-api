# frozen_string_literal: true

require 'rails_helper'
require 'rake'

RSpec.describe 'safeguarding_flags', type: :task do
  describe ':removals_for_previous_week' do
    let(:task) { Rake::Task['safeguarding_flags:removals_for_previous_week'] }
    let(:start_of_this_week) { Time.zone.now.beginning_of_week(:monday) }
    let(:owner_id) { SecureRandom.uuid }
    let(:teacher_id) { SecureRandom.uuid }

    it 'prints a command for every owner and teacher archived during the previous week' do
      create(:owner_role, user_id: owner_id, archived_at: start_of_this_week - 1.week)
      create(:teacher_role, user_id: teacher_id, archived_at: (start_of_this_week - 1.day).end_of_day)
      stub_user_info_api_fetch_by_ids(
        user_ids: [owner_id, teacher_id],
        users: [
          { id: owner_id, email: 'owner@example.com' },
          { id: teacher_id, email: 'teacher@example.com' }
        ]
      )

      expect { task.invoke }.to output(
        "Found 2 roles archived in the previous week (#{(start_of_this_week - 1.week).to_date} to #{start_of_this_week.to_date})\n" \
        "node profile-cli remove-safeguarding-flag owner@example.com school:owner\n" \
        "node profile-cli remove-safeguarding-flag teacher@example.com school:teacher\n"
      ).to_stdout
    end

    it 'excludes roles archived before the previous week' do
      create(:owner_role, user_id: owner_id, archived_at: start_of_this_week - 8.days)

      expect { task.invoke }.to output(
        "Found 0 roles archived in the previous week (#{(start_of_this_week - 1.week).to_date} to #{start_of_this_week.to_date})\n"
      ).to_stdout
    end

    it 'accepts a weeks_ago argument to specify how many weeks to check' do
      create(:owner_role, user_id: owner_id, archived_at: start_of_this_week - 2.weeks)
      create(:teacher_role, user_id: teacher_id, archived_at: (start_of_this_week - 3.weeks).end_of_day)
      stub_user_info_api_fetch_by_ids(
        user_ids: [owner_id],
        users: [
          { id: owner_id, email: 'owner@example.com' }
        ]
      )

      weeks_ago = 2

      expect { task.invoke(weeks_ago) }.to output(
        "Found 1 roles archived in the previous week (#{(start_of_this_week - (weeks_ago * 1.week)).to_date} to #{start_of_this_week.to_date})\n" \
        "node profile-cli remove-safeguarding-flag owner@example.com school:owner\n"
      ).to_stdout
    end
  end
end
