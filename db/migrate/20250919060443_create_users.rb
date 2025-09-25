class CreateUsers < ActiveRecord::Migration[7.0]
  def change
    create_table :users do |t|
      t.string  :name
      t.string  :email, null: false, index: { unique: true }
      t.integer :role, null: false, default: 4
      t.references :group, foreign_key: { to_table: :user_groups }, index: true
      t.timestamps
    end
  end
end
