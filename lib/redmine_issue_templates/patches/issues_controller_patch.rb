# frozen_string_literal: true

module RedmineIssueTemplates
  module Patches
    # Pre-fills a new issue's description from its project and tracker's IssueTemplate.
    # Only replaces the description while it's still blank or unchanged from a template, so
    # switching trackers keeps swapping the template in until the user edits the text.
    module IssuesControllerPatch
      def self.included(base)
        base.class_eval do
          alias_method :build_new_issue_from_params_without_issue_templates, :build_new_issue_from_params
          alias_method :build_new_issue_from_params, :build_new_issue_from_params_with_issue_templates
        end
      end

      def build_new_issue_from_params_with_issue_templates
        build_new_issue_from_params_without_issue_templates
        apply_issue_template
      end

      private

      def apply_issue_template
        return unless action_name == "new"
        return unless @issue&.new_record?
        return if params[:copy_from].present?
        return unless @issue.project && @issue.tracker
        return unless pristine_template_description?

        template = IssueTemplate.find_by(project: @issue.project, tracker: @issue.tracker)
        @issue.description = template&.content.to_s
      end

      def pristine_template_description?
        @issue.description.blank? ||
          IssueTemplate.where(project: @issue.project).exists?(content: @issue.description)
      end
    end
  end
end

unless IssuesController.included_modules.include?(RedmineIssueTemplates::Patches::IssuesControllerPatch)
  IssuesController.include RedmineIssueTemplates::Patches::IssuesControllerPatch
end
