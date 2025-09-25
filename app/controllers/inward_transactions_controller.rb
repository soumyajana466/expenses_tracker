class InwardTransactionsController < ApplicationController
  before_action :set_transaction, only: %i[show edit update destroy]

  def index
    @inward_transactions = InwardTransaction.includes(:user, :contribution_plan).order(transaction_date: :desc)
    @users = User.all
    @contribution_plans = ContributionPlan.all
    
    # Data for charts
    @monthly_data = get_monthly_inward_data
    @user_contribution_data = get_user_contribution_data
    @payment_mode_data = get_payment_mode_data
    
    respond_to do |format|
      format.html
      format.json do
        render json: {
          transactions: @inward_transactions,
          monthly_data: @monthly_data,
          user_contributions: @user_contribution_data,
          payment_modes: @payment_mode_data
        }
      end
    end
  end

  def show
    # For HTML requests, this will render the show view
    # For JSON requests, it will render JSON
    respond_to do |format|
      format.html
      format.json { render json: @transaction }
    end
  end

  def new
    @inward_transaction = InwardTransaction.new
    @users = User.all
    @contribution_plans = ContributionPlan.all
  end

  def edit
    @users = User.all
    @contribution_plans = ContributionPlan.all
  end

  def create
    @inward_transaction = InwardTransaction.new(transaction_params)
    @users = User.all
    @contribution_plans = ContributionPlan.all
    
    if @inward_transaction.save
      respond_to do |format|
        format.html { redirect_to @inward_transaction, notice: 'Inward transaction was successfully created.' }
        format.json { render json: @inward_transaction, status: :created }
      end
    else
      respond_to do |format|
        format.html { render :new }
        format.json { render json: { errors: @inward_transaction.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def update
    if @transaction.update(transaction_params)
      respond_to do |format|
        format.html { redirect_to @transaction, notice: 'Inward transaction was successfully updated.' }
        format.json { render json: @transaction }
      end
    else
      @users = User.all
      @contribution_plans = ContributionPlan.all
      respond_to do |format|
        format.html { render :edit }
        format.json { render json: { errors: @transaction.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @transaction.destroy
    respond_to do |format|
      format.html { redirect_to inward_transactions_url, notice: 'Inward transaction was successfully deleted.' }
      format.json { head :no_content }
    end
  end

  private

  def set_transaction
    @transaction = InwardTransaction.find(params[:id])
  end

  def transaction_params
    params.require(:inward_transaction).permit(:user_id, :contribution_plan_id, :transaction_date, :amount, :verified_amount, :reason, :transaction_ref, :payment_mode, :status)
  end

  def get_monthly_inward_data
    # Get last 6 months of inward transaction data
    6.times.map do |i|
      month = i.months.ago.beginning_of_month
      month_end = month.end_of_month
      {
        month: month.strftime('%b %Y'),
        amount: InwardTransaction.where(transaction_date: month..month_end).sum(:amount),
        count: InwardTransaction.where(transaction_date: month..month_end).count
      }
    end.reverse
  end

  def get_user_contribution_data
    InwardTransaction.joins(:user)
                    .group('users.name')
                    .sum(:amount)
                    .sort_by { |_, amount| -amount }
                    .first(10) # Top 10 contributors
  end

  def get_payment_mode_data
    InwardTransaction.group(:payment_mode).count
  end
end
