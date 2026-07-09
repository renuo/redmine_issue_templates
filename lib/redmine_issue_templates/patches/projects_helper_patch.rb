# frozen_string_literal: true

module RedmineIssueTemplates
  module Patches
    module ProjectsHelperPatch
      def self.included(base)
        base.class_eval do
          alias_method :project_settings_tabs_without_issue_templates, :project_settings_tabs
          alias_method :project_settings_tabs, :project_settings_tabs_with_issue_templates
        end
      end

      def project_settings_tabs_with_issue_templates
        project_settings_tabs_without_issue_templates << {
          name: "issue_templates", action: :manage_issue_templates,
          partial: "projects/settings/issue_templates", label: :label_issue_template_plural
        }
      end
    end
  end
end

unless ProjectsHelper.included_modules.include?(RedmineIssueTemplates::Patches::ProjectsHelperPatch)
  ProjectsHelper.include RedmineIssueTemplates::Patches::ProjectsHelperPatch
end
