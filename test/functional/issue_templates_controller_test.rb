# frozen_string_literal: true

require_relative "../test_helper"

class IssueTemplatesControllerTest < Redmine::ControllerTest
  fixtures :users, :email_addresses, :roles, :projects, :members, :member_roles,
           :trackers, :projects_trackers, :enabled_modules

  def setup
    @project = Project.find(1)
    @role = Role.find(1)
    @role.add_permission!(:manage_issue_templates)

    User.current = User.find(2)
    @request.session[:user_id] = 2
  end

  # --- index ---------------------------------------------------------------

  def test_index_redirects_to_the_settings_tab
    get :index, params: { project_id: @project.id }

    assert_redirected_to "/projects/#{@project.identifier}/settings/issue_templates"
  end

  def test_index_requires_permission
    @role.remove_permission!(:manage_issue_templates)

    get :index, params: { project_id: @project.id }

    assert_response 403
  end

  # --- new / create ----------------------------------------------------------

  def test_new_renders_form
    get :new, params: { project_id: @project.id, tracker_id: 1 }

    assert_response :success
    assert_select "select#issue_template_tracker_id"
    assert_select "a", text: "Cancel", href: "/projects/#{@project.identifier}/settings/issue_templates"
  end

  def test_create_saves_template
    assert_difference "IssueTemplate.count" do
      post :create, params: {
        project_id: @project.id,
        issue_template: { tracker_id: 1, content: "h2. Steps to reproduce" }
      }
    end

    assert_redirected_to "/projects/#{@project.identifier}/settings/issue_templates"
  end

  def test_create_without_permission_is_forbidden
    @role.remove_permission!(:manage_issue_templates)

    post :create, params: {
      project_id: @project.id,
      issue_template: { tracker_id: 1, content: "h2. Steps to reproduce" }
    }

    assert_response 403
  end

  def test_create_rejects_duplicate_tracker
    FactoryBot.create(:issue_template, project: @project, tracker: Tracker.find(1))

    assert_no_difference "IssueTemplate.count" do
      post :create, params: {
        project_id: @project.id,
        issue_template: { tracker_id: 1, content: "Another template" }
      }
    end

    assert_response :success
  end

  # --- edit / update ---------------------------------------------------------

  def test_update_changes_content
    template = FactoryBot.create(:issue_template, project: @project, tracker: Tracker.find(1))

    put :update, params: {
      project_id: @project.id,
      id: template.id,
      issue_template: { content: "Updated content" }
    }

    assert_redirected_to "/projects/#{@project.identifier}/settings/issue_templates"
    assert_equal "Updated content", template.reload.content
  end

  # --- destroy ---------------------------------------------------------------

  def test_destroy_removes_template
    template = FactoryBot.create(:issue_template, project: @project, tracker: Tracker.find(1))

    assert_difference "IssueTemplate.count", -1 do
      delete :destroy, params: { project_id: @project.id, id: template.id }
    end
  end
end
