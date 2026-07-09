# frozen_string_literal: true

require_relative "../test_helper"

class IssueTemplateTest < ActiveSupport::TestCase
  fixtures :projects, :trackers, :projects_trackers, :issue_statuses

  def setup
    @project = Project.find(1)
    @tracker = @project.trackers.first
  end

  def test_valid_template_saves
    template = FactoryBot.build(:issue_template, project: @project, tracker: @tracker)

    assert template.save
  end

  def test_content_is_required
    template = FactoryBot.build(:issue_template, project: @project, tracker: @tracker, content: nil)

    assert_not template.save
    assert_includes template.errors[:content], "cannot be blank"
  end

  def test_tracker_is_unique_within_project
    FactoryBot.create(:issue_template, project: @project, tracker: @tracker)
    duplicate = FactoryBot.build(:issue_template, project: @project, tracker: @tracker)

    assert_not duplicate.save
    assert_includes duplicate.errors[:tracker_id], "has already been taken"
  end

  def test_same_tracker_is_allowed_in_a_different_project
    other_project = Project.find(5)
    FactoryBot.create(:issue_template, project: @project, tracker: @tracker)
    template = FactoryBot.build(:issue_template, project: other_project, tracker: @tracker)

    assert template.save
  end

  def test_tracker_must_be_enabled_on_the_project
    disabled_tracker = Tracker.create!(name: "Unrelated tracker", default_status: IssueStatus.first)
    template = FactoryBot.build(:issue_template, project: @project, tracker: disabled_tracker)

    assert_not template.save
    assert_includes template.errors[:tracker_id], "is invalid"
  end

  def test_project_and_tracker_destroy_their_templates
    assert_equal :destroy, Project.reflect_on_association(:issue_templates).options[:dependent]
    assert_equal :destroy, Tracker.reflect_on_association(:issue_templates).options[:dependent]
  end
end
