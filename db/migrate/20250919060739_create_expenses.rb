class CreateExpenses < ActiveRecord::Migration[7.0]
  def change
    create_table :expenses do |t|
      t.references :requested_by, foreign_key: { to_table: :users }
      t.references :approved_by, foreign_key: { to_table: :users }
      t.decimal :total_amount, precision: 12, scale: 2
      t.text    :description
      t.integer :status, null: false, default: 0
      t.timestamps
    end
  end
end
