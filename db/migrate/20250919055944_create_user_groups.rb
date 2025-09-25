class CreateUserGroups < ActiveRecord::Migration[7.0]
  def change
    create_table :user_groups do |t|
      t.string  :name, null: false
      t.text    :description
      t.decimal :default_amount, precision: 12, scale: 2, default: 0.0
      t.integer :default_frequency, null: false, default: 0 
      t.timestamps
    end
  end
end
