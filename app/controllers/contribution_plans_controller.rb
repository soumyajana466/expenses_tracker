class ContributionPlansController < ApplicationController
  before_action :set_contribution_plan, only: [:show, :edit, :update, :destroy]
  before_action :set_user, only: [:create]
  before_action :set_group, only: [:create]

  def index
    if params[:user_id]
      @contribution_plans = User.find(params[:user_id]).contribution_plans.includes(:user, :group)
    elsif params[:group_id]
      @contribution_plans = UserGroup.find(params[:group_id]).contribution_plans.includes(:user, :group)
    else
      @contribution_plans = ContributionPlan.includes(:user, :group).all
    end

    @users = User.all
    @groups = UserGroup.all

    respond_to do |format|
      format.html # renders contribution_plans/index.html.erb
      format.json do
        render json: @contribution_plans.as_json(include: {
          user: { only: [:id, :name, :email] },
          group: { only: [:id, :name] }
        })
      end
    end
  end

  def show
    respond_to do |format|
      format.html # renders contribution_plans/show.html.erb
      format.json do
        render json: @contribution_plan.as_json(include: {
          user: { only: [:id, :name, :email] },
          group: { only: [:id, :name] },
          inward_transactions: { only: [:id, :amount, :transaction_date, :description] }
        })
      end
    end
  end

  def new
    @contribution_plan = ContributionPlan.new
    @users = User.all
    @groups = UserGroup.all
  end

  def edit
    @users = User.all
    @groups = UserGroup.all
  end

  def create
    @contribution_plan = ContributionPlan.new(contribution_plan_params)
    @contribution_plan.user = @user if @user
    @contribution_plan.group = @group if @group

    respond_to do |format|
      if @contribution_plan.save
        format.html { redirect_to contribution_plans_path, notice: 'Contribution plan created successfully' }
        format.json do
          render json: @contribution_plan.as_json(include: {
            user: { only: [:id, :name, :email] },
            group: { only: [:id, :name] }
          }), status: :created
        end
      else
        @users = User.all
        @groups = UserGroup.all
        format.html { render :new }
        format.json { render json: @contribution_plan.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @contribution_plan.update(contribution_plan_params)
        format.html { redirect_to contribution_plans_path, notice: 'Contribution plan updated successfully' }
        format.json do
          render json: @contribution_plan.as_json(include: {
            user: { only: [:id, :name, :email] },
            group: { only: [:id, :name] }
          })
        end
      else
        @users = User.all
        @groups = UserGroup.all
        format.html { render :edit }
        format.json { render json: @contribution_plan.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @contribution_plan.destroy
    respond_to do |format|
      format.html { redirect_to contribution_plans_path, notice: 'Contribution plan deleted successfully' }
      format.json { head :no_content }
    end
  end

  # Custom endpoints
  def by_frequency
    frequency = params[:frequency]
    if ContributionPlan.frequencies.key?(frequency)
      plans = ContributionPlan.where(frequency: frequency).includes(:user, :group)
      render json: plans.as_json(include: {
        user: { only: [:id, :name, :email] },
        group: { only: [:id, :name] }
      })
    else
      render json: { error: "Invalid frequency" }, status: :bad_request
    end
  end

  def summary
    summary_data = {
      total_plans: ContributionPlan.count,
      by_frequency: ContributionPlan.group(:frequency).count,
      total_monthly_amount: ContributionPlan.where(frequency: :monthly).sum(:amount),
      total_quarterly_amount: ContributionPlan.where(frequency: :quarterly).sum(:amount),
      total_semi_annual_amount: ContributionPlan.where(frequency: :semi_annual).sum(:amount),
      total_annual_amount: ContributionPlan.where(frequency: :annual).sum(:amount)
    }
    render json: summary_data
  end

  private

  def set_contribution_plan
    @contribution_plan = ContributionPlan.find(params[:id])
  end

  def set_user
    @user = User.find(params[:user_id]) if params[:user_id]
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  def set_group
    @group = UserGroup.find(params[:group_id]) if params[:group_id]
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Group not found" }, status: :not_found
  end

  def contribution_plan_params
    params.require(:contribution_plan).permit(:amount, :frequency, :user_id, :group_id)
  end
end