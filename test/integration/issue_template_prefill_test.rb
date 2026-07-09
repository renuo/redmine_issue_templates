# frozen_string_literal: true

require_relative "../test_helper"

# Exercises the IssuesController patch through the full stack: opening/reloading the new-issue
# form is what actually needs to pick up the right template per tracker.
class IssueTemplatePrefillTest < Redmine::IntegrationTest
  fixtures :users, :email_addresses, :roles, :projects, :members, :member_roles,
           :trackers, :projects_trackers, :issue_statuses, :enumerations, :enabled_modules

  def setup
    super
    @project = Project.find(1)
    @bug = Tracker.find(1)
    @feature = Tracker.find(2)
    FactoryBot.create(:issue_template, project: @project, tracker: @bug, content: "Bug template")
    FactoryBot.create(:issue_template, project: @project, tracker: @feature, content: "Feature template")

    Role.find(1).add_permission!(:add_issues)
    log_user("jsmith", "jsmith")
  end

  def test_new_issue_form_prefills_description_for_default_tracker
    get "/projects/#{@project.identifier}/issues/new"

    assert_response :success
    assert_select "textarea#issue_description", text: "Bug template"
  end

  def test_switching_tracker_swaps_the_template
    get "/projects/#{@project.identifier}/issues/new", params: { issue: { tracker_id: @feature.id } }

    assert_response :success
    assert_select "textarea#issue_description", text: "Feature template"
  end

  def test_switching_tracker_swaps_a_still_pristine_prefilled_template
    # The Bug template was pre-filled on the first load and the user hasn't touched it, so the
    # description submitted back is still exactly the Bug template text.
    get "/projects/#{@project.identifier}/issues/new",
        params: { issue: { tracker_id: @feature.id, description: "Bug template" } }

    assert_response :success
    assert_select "textarea#issue_description", text: "Feature template"
  end

  def test_switching_tracker_does_not_overwrite_typed_description
    get "/projects/#{@project.identifier}/issues/new",
        params: { issue: { tracker_id: @feature.id, description: "My own text" } }

    assert_response :success
    assert_select "textarea#issue_description", text: "My own text"
  end

  def test_tracker_without_template_leaves_description_blank
    other_tracker = Tracker.find(3)

    get "/projects/#{@project.identifier}/issues/new", params: { issue: { tracker_id: other_tracker.id } }

    assert_response :success
    assert_select "textarea#issue_description", text: ""
  end

  def test_create_does_not_silently_apply_a_template
    assert_difference "Issue.count" do
      post "/projects/#{@project.identifier}/issues", params: {
        issue: { tracker_id: @bug.id, subject: "API-style create", description: "" }
      }
    end

    assert_equal "", Issue.last.description.to_s
  end
end
