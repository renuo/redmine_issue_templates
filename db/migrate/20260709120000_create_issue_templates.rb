# frozen_string_literal: true

# Migration version 7.2 (not 8.x) so it loads on the oldest supported Redmine (6.0 -> Rails 7.2)
# as well as newer ones (Redmine 6.1+/master -> Rails 8.x, which still accepts 7.2).
class CreateIssueTemplates < ActiveRecord::Migration[7.2]
  def change
    create_table :issue_templates do |t|
      t.references :project, null: false, foreign_key: true
      t.references :tracker, null: false, foreign_key: true
      t.text :content, null: false
      t.timestamps
    end

    add_index :issue_templates, %i[project_id tracker_id], unique: true
  end
end
