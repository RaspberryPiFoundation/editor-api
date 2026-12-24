# frozen_string_literal: true

require 'rails_helper'
require 'rake'

RSpec.describe 'safeguarding_flags', type: :task do
  describe ':print_removals' do
    let(:task) { Rake::Task['safeguarding_flags:print_removals'] }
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
        "Found 2 roles archived between (#{(start_of_this_week - 1.week).to_date} and #{start_of_this_week.to_date})\n" \
        "node profile-cli remove-safeguarding-flag owner@example.com school:owner\n" \
        "node profile-cli remove-safeguarding-flag teacher@example.com school:teacher\n"
      ).to_stdout
    end

    it 'excludes roles archived before the previous week' do
      create(:owner_role, user_id: owner_id, archived_at: start_of_this_week - 8.days)

      expect { task.invoke }.to output(
        "Found 0 roles archived between (#{(start_of_this_week - 1.week).to_date} and #{start_of_this_week.to_date})\n"
      ).to_stdout
    end

    it 'accepts a weeks_ago argument to specify how many weeks to check' do
      start_date = Date.parse('2026-10-01')
      end_date = Date.parse('2026-11-01')

      create(:owner_role, user_id: owner_id, archived_at: start_date)
      create(:teacher_role, user_id: teacher_id, archived_at: end_date + 1.day)
      stub_user_info_api_fetch_by_ids(
        user_ids: [owner_id],
        users: [
          { id: owner_id, email: 'owner@example.com' }
        ]
      )

      expect { task.invoke(start_date.to_s, end_date.to_s) }.to output(
        "Found 1 roles archived between (#{start_date} and #{end_date})\n" \
        "node profile-cli remove-safeguarding-flag owner@example.com school:owner\n"
      ).to_stdout
    end
  end
end
