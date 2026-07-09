# frozen_string_literal: true

FactoryBot.define do
  factory :issue_template do
    project { Project.find(1) }
    tracker { project.trackers.first }
    content { "h2. Steps to reproduce\n\nh2. Expected result" }
  end
end
