class OutwardTransactionsController < ApplicationController
  before_action :set_transaction, only: [:show, :edit, :update, :destroy]

  def index
    @outward_transactions = OutwardTransaction.includes(:requested_by_user, :approved_by_user, :expense).order(transaction_date: :desc)
    @users = User.all
    @expenses = Expense.all
  end

  def show
    respond_to do |format|
      format.html
      format.json { render json: @transaction }
    end
  end

  def new
    @outward_transaction = OutwardTransaction.new
    @users = User.all
    @expenses = Expense.where(status: 'approved')
  end

  def edit
    @users = User.all
    @expenses = Expense.all
  end

  def create
    @outward_transaction = OutwardTransaction.new(transaction_params)
    @users = User.all
    @expenses = Expense.all
    
    if @outward_transaction.save
      respond_to do |format|
        format.html { redirect_to @outward_transaction, notice: 'Outward transaction was successfully created.' }
        format.json { render json: @outward_transaction, status: :created }
      end
    else
      respond_to do |format|
        format.html { render :new }
        format.json { render json: @outward_transaction.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    if @transaction.update(transaction_params)
      respond_to do |format|
        format.html { redirect_to @transaction, notice: 'Outward transaction was successfully updated.' }
        format.json { render json: @transaction }
      end
    else
      @users = User.all
      @expenses = Expense.all
      respond_to do |format|
        format.html { render :edit }
        format.json { render json: @transaction.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @transaction.destroy
    respond_to do |format|
      format.html { redirect_to outward_transactions_url, notice: 'Outward transaction was successfully deleted.' }
      format.json { head :no_content }
    end
  end

  private

  def set_transaction
    @transaction = OutwardTransaction.find(params[:id])
  end

  def transaction_params
    params.require(:outward_transaction).permit(
      :requested_by_id, :approved_by_id, :expense_id,
      :transaction_date, :amount, :reason, :transaction_ref,
      :payment_mode, :status
    )
  end
end
