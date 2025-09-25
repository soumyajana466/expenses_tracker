class CreateOutwardTransactions < ActiveRecord::Migration[7.0]
  def change
    create_table :outward_transactions do |t|
      t.references :requested_by, foreign_key: { to_table: :users }
      t.references :approved_by,  foreign_key: { to_table: :users }
      t.references :expense, foreign_key: true
      t.date    :transaction_date
      t.decimal :amount, precision: 12, scale: 2
      t.text    :reason
      t.string  :transaction_ref
      t.integer :payment_mode, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.timestamps
    end
  end
end
