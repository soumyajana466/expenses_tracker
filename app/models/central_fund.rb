class CentralFund < ApplicationRecord
  validates :total_balance, numericality: true
end