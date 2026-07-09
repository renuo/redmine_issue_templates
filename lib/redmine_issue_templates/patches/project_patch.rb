# frozen_string_literal: true

module RedmineIssueTemplates
  module Patches
    module ProjectPatch
    end
  end
end

unless Project.included_modules.include?(RedmineIssueTemplates::Patches::ProjectPatch)
  Project.has_many :issue_templates, dependent: :destroy
  Project.include RedmineIssueTemplates::Patches::ProjectPatch
end
