class InwardTransaction < ApplicationRecord
  belongs_to :user
  belongs_to :contribution_plan, optional: true

  enum :payment_mode, { upi: 0, cash: 1 }
  enum :status, { pending: 0, completed: 1, failed: 2 }

  validates :amount, numericality: true, allow_nil: true
end