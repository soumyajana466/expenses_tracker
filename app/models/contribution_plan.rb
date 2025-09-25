class ContributionPlan < ApplicationRecord
  belongs_to :user
  belongs_to :group, class_name: 'UserGroup'

  has_many :inward_transactions, dependent: :nullify

  enum :frequency, { monthly: 0, quarterly: 1, semi_annual: 2, annual: 3 }

  validates :amount, numericality: { greater_than_or_equal_to: 0 }, presence: true
end