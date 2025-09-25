class UsersController < ApplicationController
  before_action :set_user, only: [:show, :edit, :update, :destroy]

  def index
    @users = User.includes(:group, :contribution_plans).all
    @groups = UserGroup.all
    
    # Filter by group if provided
    @users = @users.where(group_id: params[:group_id]) if params[:group_id].present?
    # Filter by role if provided
    @users = @users.where(role: params[:role]) if params[:role].present?
    
    respond_to do |format|
      format.json do
        render json: @users.as_json(include: {
          group: { only: [:id, :name] },
          contribution_plans: { only: [:id, :amount, :frequency] }
        })
      end
      format.html # renders users/index.html.erb
    end
  end

  def show
    respond_to do |format|
      format.json do
        render json: @user.as_json(include: {
          group: { only: [:id, :name, :default_frequency] },
          contribution_plans: { only: [:id, :amount, :frequency] },
          inward_transactions: { only: [:id, :amount, :transaction_date] },
          requested_expenses: { only: [:id, :total_amount, :description, :status] },
          requested_outward_transactions: { only: [:id, :amount, :description, :status] }
        })
      end
      format.html # renders users/show.html.erb
    end
  end

  def new
    @user = User.new
    @groups = UserGroup.all
  end

  def edit
    @groups = UserGroup.all
  end

  def create
    @user = User.new(user_params)
    respond_to do |format|
      if @user.save
        format.json do
          render json: @user.as_json(include: {
            group: { only: [:id, :name] }
          }), status: :created
        end
        format.html { redirect_to users_path, notice: 'User created successfully' }
      else
        @users = User.includes(:group, :contribution_plans).all
        @groups = UserGroup.all
        format.json { render json: @user.errors, status: :unprocessable_entity }
        format.html { render :index, alert: 'Error creating user' }
      end
    end
  end

  def update
    respond_to do |format|
      if @user.update(user_params)
        format.json do
          render json: @user.as_json(include: {
            group: { only: [:id, :name] }
          })
        end
        format.html { redirect_to users_path, notice: 'User updated successfully' }
      else
        format.json { render json: @user.errors, status: :unprocessable_entity }
        format.html { render :show, alert: 'Error updating user' }
      end
    end
  end

  def destroy
    @user.destroy
    respond_to do |format|
      format.json { head :no_content }
      format.html { redirect_to users_path, notice: 'User deleted successfully' }
    end
  end

  # Custom actions
  def by_role
    role = params[:role]
    respond_to do |format|
      if User.roles.key?(role)
        users = User.where(role: role).includes(:group)
        format.json do
          render json: users.as_json(include: {
            group: { only: [:id, :name] }
          })
        end
        format.html { redirect_to root_path }
      else
        format.json { render json: { error: "Invalid role" }, status: :bad_request }
        format.html { redirect_to root_path, alert: "Invalid role" }
      end
    end
  end

  def summary
    summary_data = {
      total_users: User.count,
      by_role: User.group(:role).count,
      users_with_groups: User.joins(:group).count,
      users_without_groups: User.where(group: nil).count
    }
    respond_to do |format|
      format.json { render json: summary_data }
      format.html { redirect_to root_path }
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:name, :email, :role, :group_id)
  end
end
