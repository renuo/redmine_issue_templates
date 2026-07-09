# frozen_string_literal: true

require "redmine"

require_relative "lib/redmine_issue_templates"

Redmine::Plugin.register :redmine_issue_templates do
  name "Redmine Issue Templates"
  author "Renuo AG"
  description "Per-tracker issue description templates that pre-fill the new issue form."
  version RedmineIssueTemplates::VERSION
  url "https://github.com/renuo/redmine_issue_templates"
  author_url "https://github.com/renuo"

  requires_redmine version_or_higher: "6.0.0"

  # Issue templates are managed alongside categories/versions, inside the existing Issue
  # tracking module rather than a module of their own.
  project_module :issue_tracking do
    permission :manage_issue_templates,
               { issue_templates: %i[index new create edit update destroy] },
               require: :member
  end
end
