class ExpensesController < ApplicationController
  before_action :set_expense, only: [:show, :edit, :update, :destroy, :approve, :reject]

  def index
    @expenses = Expense.includes(:requested_by, :approved_by, :outward_transactions).all
    @users = User.all
    
    # Filter by status if provided
    @expenses = @expenses.where(status: params[:status]) if params[:status].present?
    
    respond_to do |format|
      format.html # renders expenses/index.html.erb
      format.json do
        render json: @expenses.as_json(include: {
          requested_by: { only: [:id, :name, :email] },
          approved_by: { only: [:id, :name, :email] },
          outward_transactions: { only: [:id, :amount, :transaction_date] }
        })
      end
    end
  end

  def show
    respond_to do |format|
      format.html # renders expenses/show.html.erb
      format.json do
        render json: @expense.as_json(include: {
          requested_by: { only: [:id, :name, :email] },
          approved_by: { only: [:id, :name, :email] },
          outward_transactions: { only: [:id, :amount, :transaction_date, :description] }
        })
      end
    end
  end

  def new
    @expense = Expense.new
    @users = User.all
  end

  def edit
    @users = User.all
  end

  def create
    @expense = Expense.new(expense_params)
    respond_to do |format|
      if @expense.save
        format.html { redirect_to expenses_path, notice: 'Expense created successfully' }
        format.json do
          render json: @expense.as_json(include: {
            requested_by: { only: [:id, :name, :email] }
          }), status: :created
        end
      else
        @users = User.all
        format.html { render :new }
        format.json { render json: @expense.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @expense.update(expense_params)
        format.html { redirect_to expenses_path, notice: 'Expense updated successfully' }
        format.json do
          render json: @expense.as_json(include: {
            requested_by: { only: [:id, :name, :email] },
            approved_by: { only: [:id, :name, :email] }
          })
        end
      else
        @users = User.all
        format.html { render :edit }
        format.json { render json: @expense.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @expense.destroy
    respond_to do |format|
      format.html { redirect_to expenses_path, notice: 'Expense deleted successfully' }
      format.json { head :no_content }
    end
  end

  # Custom actions
  def approve
    approver = User.find(params[:approved_by_id]) if params[:approved_by_id].present?
    respond_to do |format|
      if @expense.update(status: :approved, approved_by: approver)
        format.html { redirect_to expenses_path, notice: 'Expense approved successfully' }
        format.json { render json: { message: "Expense approved successfully", expense: @expense } }
      else
        format.html { redirect_to expenses_path, alert: 'Error approving expense' }
        format.json { render json: @expense.errors, status: :unprocessable_entity }
      end
    end
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html { redirect_to expenses_path, alert: 'Approver not found' }
      format.json { render json: { error: "Approver not found" }, status: :not_found }
    end
  end

  def reject
    approver = User.find(params[:approved_by_id]) if params[:approved_by_id].present?
    respond_to do |format|
      if @expense.update(status: :rejected, approved_by: approver)
        format.html { redirect_to expenses_path, notice: 'Expense rejected' }
        format.json { render json: { message: "Expense rejected", expense: @expense } }
      else
        format.html { redirect_to expenses_path, alert: 'Error rejecting expense' }
        format.json { render json: @expense.errors, status: :unprocessable_entity }
      end
    end
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html { redirect_to expenses_path, alert: 'Approver not found' }
      format.json { render json: { error: "Approver not found" }, status: :not_found }
    end
  end

  def pending
    expenses = Expense.pending.includes(:requested_by)
    render json: expenses.as_json(include: {
      requested_by: { only: [:id, :name, :email] }
    })
  end

  def summary
    summary_data = {
      total_expenses: Expense.count,
      by_status: Expense.group(:status).count,
      total_amount: Expense.sum(:total_amount),
      pending_amount: Expense.pending.sum(:total_amount),
      approved_amount: Expense.approved.sum(:total_amount),
      paid_amount: Expense.paid.sum(:total_amount)
    }
    render json: summary_data
  end

  private

  def set_expense
    @expense = Expense.find(params[:id])
  end

  def expense_params
    params.require(:expense).permit(:requested_by_id, :approved_by_id, :total_amount, :description, :status)
  end
end
