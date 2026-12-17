require 'spec_helper'
require_relative '../../lib/redmine_unregistered_watchers/issue_query_patch'

describe IssueQuery do
  describe 'filters and columns' do
    it 'has a new available column for unregistered watchers' do
      expect(IssueQuery.available_columns.find { |column| column.name == :unregistered_watchers }).to_not be_nil
    end

    it 'initialize an "unregistered_watchers" filter' do
      query = IssueQuery.new
      expect(query.available_filters).to include 'unregistered_watchers'
    end
  end

  describe 'unregistered_watchers filter values' do
    fixtures :projects, :enabled_modules, :issues, :issue_statuses, :trackers,
             :users, :email_addresses, :roles, :members, :member_roles

    before do
      UnregisteredWatcher.create!(issue_id: 1, email: "public@example.com")   # public project eCookbook
      UnregisteredWatcher.create!(issue_id: 4, email: "private@example.com")  # private project OnlineStore
    end

    it 'only proposes the emails of issues visible by the user' do
      User.current = User.anonymous
      values = IssueQuery.new.available_filters['unregistered_watchers'][:values]
      expect(values).to include "public@example.com"
      expect(values).to_not include "private@example.com"
    end

    it 'proposes the emails of all issues to an administrator' do
      User.current = User.find(1)
      values = IssueQuery.new.available_filters['unregistered_watchers'][:values]
      expect(values).to include "public@example.com", "private@example.com"
    end
  end
end
