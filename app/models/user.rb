class User < ApplicationRecord
  belongs_to :group, class_name: 'UserGroup', optional: true

  has_many :contribution_plans, dependent: :destroy
  has_many :inward_transactions, dependent: :nullify
  has_many :requested_outward_transactions, class_name: 'OutwardTransaction', foreign_key: :requested_by_id
  has_many :approved_outward_transactions,  class_name: 'OutwardTransaction', foreign_key: :approved_by_id
  has_many :requested_expenses, class_name: 'Expense', foreign_key: :requested_by_id
  has_many :approved_expenses,  class_name: 'Expense', foreign_key: :approved_by_id

  enum :role, { super_admin: 0, manager: 1, approver: 2, cashier: 3, member: 4 }

  validates :email, presence: true, uniqueness: true
end