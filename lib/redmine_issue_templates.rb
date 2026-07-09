# frozen_string_literal: true

module RedmineIssueTemplates
  VERSION = "0.1.0"
end

require_relative "redmine_issue_templates/patches/project_patch"
require_relative "redmine_issue_templates/patches/tracker_patch"
require_relative "redmine_issue_templates/patches/projects_helper_patch"
require_relative "redmine_issue_templates/patches/issues_controller_patch"
