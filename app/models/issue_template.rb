# frozen_string_literal: true

# A wiki-formatted text template that pre-fills the description field when a new issue is
# created for a given tracker, one template per (project, tracker) pair.
class IssueTemplate < ApplicationRecord
  belongs_to :project
  belongs_to :tracker

  validates :content, presence: true
  validates :tracker_id, uniqueness: { scope: :project_id }
  validate :tracker_enabled_on_project

  private

  def tracker_enabled_on_project
    return if project.nil? || tracker.nil?

    errors.add(:tracker_id, :invalid) unless project.trackers.include?(tracker)
  end
end
