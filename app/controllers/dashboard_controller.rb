class DashboardController < ApplicationController
  def index
    # Initialize all variables with safe defaults
    @users = User.includes(:group).all rescue []
    @groups = UserGroup.includes(:users).all rescue []
    @expenses = Expense.includes(:requested_by, :approved_by).all rescue []
    @inward_transactions = InwardTransaction.includes(:user).all rescue []
    @outward_transactions = OutwardTransaction.includes(:requested_by, :approved_by).all rescue []
    
    # Calculate total fund more efficiently and safely
    @total_inward = InwardTransaction.sum(:amount) || 0 rescue 0
    @total_outward = OutwardTransaction.where(status: 'completed').sum(:amount) || 0 rescue 0
    @total_fund = @total_inward - @total_outward
    
    # Data for charts with safe defaults
    @user_roles_data = User.group(:role).count rescue {}
    @user_roles_data = { 'No Users' => 1 } if @user_roles_data.empty?
    
    @monthly_transactions = get_monthly_transaction_data || []
    @transaction_status_data = get_transaction_status_data || {}
    @expense_categories_data = get_expense_categories_data || {}
    
    # Ensure safe defaults for embedded JavaScript
    @user_roles_data ||= {}
    @monthly_transactions ||= []
    @transaction_status_data ||= {}
    
    # Generate JSON for charts with error handling
    begin
      @user_roles_chart_json = generate_user_roles_chart_json
      @monthly_transactions_chart_json = generate_monthly_transactions_chart_json
      @transaction_status_chart_json = generate_transaction_status_chart_json
      
      # Validate JSON is properly formed
      JSON.parse(@user_roles_chart_json)
      JSON.parse(@monthly_transactions_chart_json)
      JSON.parse(@transaction_status_chart_json)
      
    rescue => e
      Rails.logger.error "Error generating chart JSON: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      # Provide fallback chart data
      @user_roles_chart_json = '{"labels":["Error Loading Data"],"datasets":[{"data":[1],"backgroundColor":["#dc3545"]}]}'
      @monthly_transactions_chart_json = '{"labels":["Error"],"datasets":[{"label":"Error","data":[1],"backgroundColor":["#dc3545"]}]}'
      @transaction_status_chart_json = '{"labels":["Error Loading Data"],"datasets":[{"data":[1],"backgroundColor":["#dc3545"]}]}'
    end
    
    # Debug output (remove in production)
    Rails.logger.info "User roles data: #{@user_roles_data.inspect}"
    Rails.logger.info "Monthly transactions data: #{@monthly_transactions.inspect}"
    Rails.logger.info "Transaction status data: #{@transaction_status_data.inspect}"
    Rails.logger.info "User roles chart JSON: #{@user_roles_chart_json}"
    Rails.logger.info "Monthly transactions chart JSON: #{@monthly_transactions_chart_json}"
    Rails.logger.info "Transaction status chart JSON: #{@transaction_status_chart_json}"
    
    respond_to do |format|
      format.html # renders dashboard/index.html.haml
      format.json do
        render json: {
          user_roles: @user_roles_data,
          monthly_transactions: @monthly_transactions,
          transaction_status: @transaction_status_data,
          expense_categories: @expense_categories_data
        }
      end
    end
  end

  private

  def safe_execute(&block)
    begin
      yield
    rescue => e
      Rails.logger.error "Dashboard data error: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      nil
    end
  end

  def get_monthly_transaction_data
    # Get last 6 months of data with error handling
    result = safe_execute do
      6.times.map do |i|
        month = i.months.ago.beginning_of_month
        month_end = month.end_of_month
        {
          month: month.strftime('%b %Y'),
          inward: InwardTransaction.where(transaction_date: month..month_end).sum(:amount) || 0,
          outward: OutwardTransaction.where(transaction_date: month..month_end, status: 'completed').sum(:amount) || 0
        }
      end.reverse
    end
    
    result = result || [{ month: 'No Data', inward: 0, outward: 0 }]
    Rails.logger.info "Monthly transactions result: #{result.inspect}"
    result
  end

  def get_transaction_status_data
    # Handle both string and integer status values
    begin
      # First, let's check what status values actually exist
      all_transactions = OutwardTransaction.all
      Rails.logger.info "All outward transactions count: #{all_transactions.count}"
      Rails.logger.info "Transaction statuses: #{all_transactions.pluck(:status).uniq}"
      
      # Try different approaches to get status counts
      status_data = {}
      
      # If using enum (integer values)
      if OutwardTransaction.respond_to?(:statuses)
        OutwardTransaction.statuses.each do |status_name, status_value|
          count = OutwardTransaction.where(status: status_value).count
          status_data[status_name.to_sym] = count if count > 0
        end
      else
        # Fallback to direct status counting
        status_data = {
          completed: OutwardTransaction.where(status: [1, 'completed']).count,
          pending: OutwardTransaction.where(status: [0, 'pending']).count,
          rejected: OutwardTransaction.where(status: [2, 'rejected']).count
        }
        # Remove zero counts
        status_data = status_data.select { |k, v| v > 0 }
      end
      
    rescue => e
      Rails.logger.error "Error getting transaction status data: #{e.message}"
      status_data = {}
    end
    
    Rails.logger.info "Final transaction status data: #{status_data.inspect}"
    
    # Only return default if we truly have no transactions at all
    if status_data.empty? && OutwardTransaction.count == 0
      return { 'No Transactions' => 1 }
    end
    
    # If we have transactions but no valid status data, return empty hash
    return {} if status_data.empty?
    
    status_data
  end

  def get_expense_categories_data
    # Group expenses by category (using description as category for now)
    result = Expense.group(:description).sum(:total_amount).transform_keys { |k| k.presence || 'Other' }
    result.empty? ? { 'No Data' => 0 } : result
  end

  def generate_user_roles_chart_json
    Rails.logger.info "Generating user roles chart with data: #{@user_roles_data.inspect}"
    
    if @user_roles_data.empty? || @user_roles_data == { 'No Users' => 1 }
      return {
        labels: ["No Data"],
        datasets: [{
          data: [1],
          backgroundColor: ["#ccc"]
        }]
      }.to_json
    end
    
    {
      labels: @user_roles_data.keys.map { |k| k.to_s.humanize },
      datasets: [{
        data: @user_roles_data.values,
        backgroundColor: ["#FF6384", "#36A2EB", "#FFCE56", "#4BC0C0", "#9966FF", "#FF9F40"]
      }]
    }.to_json
  end

  def generate_monthly_transactions_chart_json
    Rails.logger.info "Generating monthly transactions chart with data: #{@monthly_transactions.inspect}"
    
    if @monthly_transactions.empty? || @monthly_transactions.all? { |d| d[:inward] == 0 && d[:outward] == 0 }
      return {
        labels: ["No Data"],
        datasets: [{
          label: "No Data",
          data: [0],
          backgroundColor: ["#ccc"]
        }]
      }.to_json
    end
    
    {
      labels: @monthly_transactions.map { |d| d[:month] },
      datasets: [
        {
          label: "Inward (₹)",
          data: @monthly_transactions.map { |d| d[:inward].to_f },
          backgroundColor: "rgba(75, 192, 192, 0.6)",
          borderColor: "rgba(75, 192, 192, 1)",
          borderWidth: 1
        },
        {
          label: "Outward (₹)", 
          data: @monthly_transactions.map { |d| d[:outward].to_f },
          backgroundColor: "rgba(255, 99, 132, 0.6)",
          borderColor: "rgba(255, 99, 132, 1)",
          borderWidth: 1
        }
      ]
    }.to_json
  end

  def generate_transaction_status_chart_json
    Rails.logger.info "Generating transaction status chart with data: #{@transaction_status_data.inspect}"
    
    if @transaction_status_data.empty? || @transaction_status_data == { 'No Transactions' => 1 }
      return {
        labels: ["No Data"],
        datasets: [{
          data: [1],
          backgroundColor: ["#ccc"]
        }]
      }.to_json
    end
    
    {
      labels: @transaction_status_data.keys.map { |k| k.to_s.humanize },
      datasets: [{
        data: @transaction_status_data.values,
        backgroundColor: ["#28a745", "#ffc107", "#dc3545"]
      }]
    }.to_json
  end
end