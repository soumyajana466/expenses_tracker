# Clear existing data
puts "Clearing existing data..."
InwardTransaction.destroy_all
OutwardTransaction.destroy_all
ContributionPlan.destroy_all
Expense.destroy_all
User.destroy_all
UserGroup.destroy_all

puts "Creating user groups..."
# Create User Groups
tech_group = UserGroup.create!(
  name: "Tech Team",
  description: "Technology department members",
  default_frequency: "monthly"
)

admin_group = UserGroup.create!(
  name: "Admin Team", 
  description: "Administrative staff",
  default_frequency: "monthly"
)

finance_group = UserGroup.create!(
  name: "Finance Team",
  description: "Finance and accounting team",
  default_frequency: "quarterly"
)

puts "Creating users..."
# Create Users
users_data = [
  { name: "John Admin", email: "admin@example.com", role: "super_admin", group: admin_group },
  { name: "Sarah Manager", email: "sarah@example.com", role: "manager", group: tech_group },
  { name: "Mike Approver", email: "mike@example.com", role: "approver", group: finance_group },
  { name: "Lisa Cashier", email: "lisa@example.com", role: "cashier", group: admin_group },
  { name: "Tom Member", email: "tom@example.com", role: "member", group: tech_group },
  { name: "Anna Member", email: "anna@example.com", role: "member", group: finance_group },
  { name: "David Member", email: "david@example.com", role: "member", group: tech_group },
  { name: "Emma Member", email: "emma@example.com", role: "member", group: admin_group }
]

users = users_data.map do |user_data|
  User.create!(user_data)
end

puts "Creating contribution plans..."
# Create Contribution Plans
contribution_plans_data = [
  { user: users[0], amount: 5000, frequency: "monthly", group: admin_group },
  { user: users[1], amount: 3000, frequency: "monthly", group: tech_group },
  { user: users[2], amount: 3000, frequency: "quarterly", group: finance_group },
  { user: users[3], amount: 2000, frequency: "monthly", group: admin_group },
  { user: users[4], amount: 1500, frequency: "monthly", group: tech_group },
  { user: users[5], amount: 2400, frequency: "quarterly", group: finance_group },
  { user: users[6], amount: 2500, frequency: "monthly", group: tech_group },
  { user: users[7], amount: 1200, frequency: "monthly", group: admin_group }
]

contribution_plans = contribution_plans_data.map do |plan_data|
  ContributionPlan.create!(plan_data)
end

puts "Creating inward transactions..."
# Create Inward Transactions (Money coming in)
inward_transactions_data = [
  { user: users[0], contribution_plan: contribution_plans[0], amount: 5000, transaction_date: 1.month.ago, status: "completed", payment_mode: "cash" },
  { user: users[1], contribution_plan: contribution_plans[1], amount: 3000, transaction_date: 3.weeks.ago, status: "completed", payment_mode: "upi" },
  { user: users[2], contribution_plan: contribution_plans[2], amount: 3000, transaction_date: 2.weeks.ago, status: "completed", payment_mode: "cash" },
  { user: users[3], contribution_plan: contribution_plans[3], amount: 2000, transaction_date: 1.week.ago, status: "completed", payment_mode: "cash" },
  { user: users[4], contribution_plan: contribution_plans[4], amount: 1500, transaction_date: 5.days.ago, status: "pending", payment_mode: "upi" },
  { user: users[5], contribution_plan: contribution_plans[5], amount: 2400, transaction_date: 3.days.ago, status: "completed", payment_mode: "cash" },
  { user: users[6], contribution_plan: contribution_plans[6], amount: 2500, transaction_date: 2.days.ago, status: "completed", payment_mode: "upi" },
  { user: users[7], contribution_plan: contribution_plans[7], amount: 1200, transaction_date: 1.day.ago, status: "pending", payment_mode: "cash" }
]

inward_transactions_data.each do |transaction_data|
  InwardTransaction.create!(transaction_data)
end

puts "Creating expenses..."
# Create Expenses
expenses_data = [
  { description: "Office supplies and stationery", total_amount: 2500, requested_by: users[1], status: "approved", approved_by: users[0] },
  { description: "Team lunch and refreshments", total_amount: 1800, requested_by: users[4], status: "pending" },
  { description: "Software licenses renewal", total_amount: 5000, requested_by: users[1], status: "approved", approved_by: users[2] },
  { description: "Office rent payment", total_amount: 15000, requested_by: users[3], status: "rejected", approved_by: users[0] },
  { description: "Equipment maintenance", total_amount: 3200, requested_by: users[6], status: "pending" }
]

expenses = expenses_data.map do |expense_data|
  Expense.create!(expense_data)
end

puts "Creating outward transactions..."
# Create Outward Transactions (Money going out)
outward_transactions_data = [
  { 
    requested_by: users[1], 
    approved_by: users[0], 
    expense: expenses[0], 
    amount: 2500, 
    transaction_date: 5.days.ago, 
    status: "completed", 
    payment_mode: "cash",
    reason: "Office supplies purchase"
  },
  { 
    requested_by: users[1], 
    approved_by: users[2], 
    expense: expenses[2], 
    amount: 5000, 
    transaction_date: 2.days.ago, 
    status: "completed", 
    payment_mode: "cash",
    reason: "Software licenses payment"
  },
  { 
    requested_by: users[4], 
    expense: expenses[1], 
    amount: 1800, 
    transaction_date: Date.current, 
    status: "pending", 
    payment_mode: "cash",
    reason: "Team lunch expenses"
  }
]

outward_transactions_data.each do |transaction_data|
  OutwardTransaction.create!(transaction_data)
end

puts "Seed data created successfully!"
puts "Created:"
puts "- #{UserGroup.count} user groups"
puts "- #{User.count} users"
puts "- #{ContributionPlan.count} contribution plans"
puts "- #{InwardTransaction.count} inward transactions"
puts "- #{OutwardTransaction.count} outward transactions"
puts "- #{Expense.count} expenses"

# Calculate and display totals
total_inward = InwardTransaction.sum(:amount)
total_outward = OutwardTransaction.where(status: 'completed').sum(:amount)
puts "Total inward: ₹#{total_inward}"
puts "Total outward: ₹#{total_outward}"
puts "Current fund balance: ₹#{total_inward - total_outward}"