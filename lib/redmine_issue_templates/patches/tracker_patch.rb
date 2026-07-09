# frozen_string_literal: true

module RedmineIssueTemplates
  module Patches
    # Without this, TrackersController#destroy would hit the issue_templates.tracker_id foreign
    # key and fail whenever a tracker still has a template.
    module TrackerPatch
    end
  end
end

unless Tracker.included_modules.include?(RedmineIssueTemplates::Patches::TrackerPatch)
  Tracker.has_many :issue_templates, dependent: :destroy
  Tracker.include RedmineIssueTemplates::Patches::TrackerPatch
end
