class Expense < ApplicationRecord
  belongs_to :requested_by, class_name: 'User', optional: true
  belongs_to :approved_by, class_name: 'User', optional: true

  has_many :outward_transactions, dependent: :nullify

  enum :status, { pending: 0, approved: 1, paid: 2, rejected: 3 }

  validates :total_amount, numericality: true, allow_nil: true
end