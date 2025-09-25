class UserGroup < ApplicationRecord
  has_many :users, foreign_key: :group_id, dependent: :nullify
  has_many :contribution_plans, foreign_key: :group_id, dependent: :destroy

  enum :default_frequency, { monthly: 0, quarterly: 1, semi_annual: 2, annual: 3 }

  validates :name, presence: true
end