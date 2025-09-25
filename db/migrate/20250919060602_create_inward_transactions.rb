class CreateInwardTransactions < ActiveRecord::Migration[7.0]
  def change
    create_table :inward_transactions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :contribution_plan, foreign_key: true
      t.date    :transaction_date
      t.decimal :amount, precision: 12, scale: 2
      t.decimal :verified_amount, precision: 12, scale: 2
      t.text    :reason
      t.string  :transaction_ref
      t.integer :payment_mode, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.timestamps
    end
  end
end
