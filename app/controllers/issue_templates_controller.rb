# frozen_string_literal: true

# Manages IssueTemplate records for a project, one per tracker.
# Requires the manage_issue_templates permission, normally granted to the Manager role.
class IssueTemplatesController < ApplicationController
  before_action :find_project_by_project_id
  before_action :authorize
  before_action :find_issue_template, only: %i[edit update destroy]

  def index
    redirect_to_settings
  end

  def new
    @issue_template = @project.issue_templates.new(tracker_id: params[:tracker_id])
  end

  def create
    @issue_template = @project.issue_templates.new(issue_template_params)

    if @issue_template.save
      flash[:notice] = l(:notice_successful_create)
      redirect_to_settings
    else
      render :new
    end
  end

  def edit; end

  def update
    if @issue_template.update(issue_template_params)
      flash[:notice] = l(:notice_successful_update)
      redirect_to_settings
    else
      render :edit
    end
  end

  def destroy
    @issue_template.destroy
    flash[:notice] = l(:notice_successful_delete)
    redirect_to_settings
  end

  private

  def redirect_to_settings
    redirect_to settings_project_path(@project, tab: "issue_templates")
  end

  def find_issue_template
    @issue_template = @project.issue_templates.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def issue_template_params
    params.require(:issue_template).permit(:tracker_id, :content)
  end
end
