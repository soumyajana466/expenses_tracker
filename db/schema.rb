# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_09_19_060851) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "central_funds", force: :cascade do |t|
    t.string "name"
    t.decimal "total_balance", precision: 14, scale: 2, default: "0.0"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "contribution_plans", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "group_id", null: false
    t.decimal "amount", precision: 12, scale: 2, default: "0.0", null: false
    t.integer "frequency", default: 0, null: false
    t.date "start_date"
    t.date "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id"], name: "index_contribution_plans_on_group_id"
    t.index ["user_id"], name: "index_contribution_plans_on_user_id"
  end

  create_table "expenses", force: :cascade do |t|
    t.bigint "requested_by_id"
    t.bigint "approved_by_id"
    t.decimal "total_amount", precision: 12, scale: 2
    t.text "description"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["approved_by_id"], name: "index_expenses_on_approved_by_id"
    t.index ["requested_by_id"], name: "index_expenses_on_requested_by_id"
  end

  create_table "inward_transactions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "contribution_plan_id"
    t.date "transaction_date"
    t.decimal "amount", precision: 12, scale: 2
    t.decimal "verified_amount", precision: 12, scale: 2
    t.text "reason"
    t.string "transaction_ref"
    t.integer "payment_mode", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contribution_plan_id"], name: "index_inward_transactions_on_contribution_plan_id"
    t.index ["user_id"], name: "index_inward_transactions_on_user_id"
  end

  create_table "outward_transactions", force: :cascade do |t|
    t.bigint "requested_by_id"
    t.bigint "approved_by_id"
    t.bigint "expense_id"
    t.date "transaction_date"
    t.decimal "amount", precision: 12, scale: 2
    t.text "reason"
    t.string "transaction_ref"
    t.integer "payment_mode", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["approved_by_id"], name: "index_outward_transactions_on_approved_by_id"
    t.index ["expense_id"], name: "index_outward_transactions_on_expense_id"
    t.index ["requested_by_id"], name: "index_outward_transactions_on_requested_by_id"
  end

  create_table "user_groups", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.decimal "default_amount"
    t.integer "default_frequency"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "email", null: false
    t.integer "role", default: 4, null: false
    t.bigint "group_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["group_id"], name: "index_users_on_group_id"
  end

  add_foreign_key "contribution_plans", "user_groups", column: "group_id"
  add_foreign_key "contribution_plans", "users"
  add_foreign_key "expenses", "users", column: "approved_by_id"
  add_foreign_key "expenses", "users", column: "requested_by_id"
  add_foreign_key "inward_transactions", "contribution_plans"
  add_foreign_key "inward_transactions", "users"
  add_foreign_key "outward_transactions", "expenses"
  add_foreign_key "outward_transactions", "users", column: "approved_by_id"
  add_foreign_key "outward_transactions", "users", column: "requested_by_id"
  add_foreign_key "users", "user_groups", column: "group_id"
end
