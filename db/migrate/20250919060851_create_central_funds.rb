class CreateCentralFunds < ActiveRecord::Migration[7.0]
  def change
    create_table :central_funds do |t|
      t.string  :name
      t.decimal :total_balance, precision: 14, scale: 2, default: 0.0
      t.timestamps
    end
  end
end
