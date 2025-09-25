class OutwardTransaction < ApplicationRecord
  belongs_to :requested_by, class_name: 'User', optional: true
  belongs_to :approved_by,  class_name: 'User', optional: true
  belongs_to :expense, optional: true

  enum :payment_mode, { upi: 0, cash: 1 }
  enum :status, { pending: 0, completed: 1, rejected: 2 }

  validates :amount, numericality: true, allow_nil: true
end