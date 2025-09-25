class UserGroupsController < ApplicationController
  before_action :set_user_group, only: [:show, :edit, :update, :destroy, :members, :add_member, :remove_member]

  def index
    @user_groups = UserGroup.includes(:users, :contribution_plans).all
    respond_to do |format|
      format.html # renders user_groups/index.html.erb
      format.json do
        render json: @user_groups.as_json(include: {
          users: { only: [:id, :name, :email, :role] },
          contribution_plans: { only: [:id, :amount, :frequency] }
        })
      end
    end
  end

  def show
    respond_to do |format|
      format.html # renders user_groups/show.html.erb
      format.json do
        render json: @user_group.as_json(include: {
          users: { only: [:id, :name, :email, :role] },
          contribution_plans: { only: [:id, :amount, :frequency, :user_id] }
        })
      end
    end
  end

  def new
    @user_group = UserGroup.new
  end

  def edit
  end

  def create
    @user_group = UserGroup.new(user_group_params)
    respond_to do |format|
      if @user_group.save
        format.html { redirect_to user_groups_path, notice: 'Group created successfully' }
        format.json { render json: @user_group, status: :created }
      else
        format.html { render :new }
        format.json { render json: @user_group.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @user_group.update(user_group_params)
        format.html { redirect_to user_groups_path, notice: 'Group updated successfully' }
        format.json { render json: @user_group }
      else
        format.html { render :edit }
        format.json { render json: @user_group.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @user_group.destroy
    respond_to do |format|
      format.html { redirect_to user_groups_path, notice: 'Group deleted successfully' }
      format.json { head :no_content }
    end
  end

  # Custom endpoints
  def members
    users = @user_group.users.includes(:contribution_plans)
    render json: users.as_json(include: {
      contribution_plans: { only: [:id, :amount, :frequency] }
    })
  end

  def add_member
    user = User.find(params[:user_id])
    user.update(group: @user_group)
    render json: { message: "User added to group successfully", user: user }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  def remove_member
    user = @user_group.users.find(params[:user_id])
    user.update(group: nil)
    render json: { message: "User removed from group successfully" }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found in this group" }, status: :not_found
  end

  private

  def set_user_group
    @user_group = UserGroup.find(params[:id])
  end

  def user_group_params
    params.require(:user_group).permit(:name, :default_frequency, :description)
  end
end