class CreateContributionPlans < ActiveRecord::Migration[7.0]
  def change
    create_table :contribution_plans do |t|
      t.references :user, null: false, foreign_key: true
      t.references :group, null: false, foreign_key: { to_table: :user_groups }
      t.decimal :amount, precision: 12, scale: 2, null: false, default: 0.0
      t.integer :frequency, null: false, default: 0
      t.date :start_date
      t.date :end_date
      t.timestamps
    end
  end
end
