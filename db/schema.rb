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

ActiveRecord::Schema[8.0].define(version: 2025_08_01_124226) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "policies", force: :cascade do |t|
    t.string "numero"
    t.integer "cliente_id"
    t.date "inicio_vigencia"
    t.date "fim_vigencia"
    t.string "status", default: "ativa"
    t.decimal "valor"
    t.decimal "premio"
    t.string "tipo_cobertura"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "nome"
    t.string "cpf"
    t.integer "role"
    t.string "telefone"
    t.date "data_nascimento"
    t.string "endereco"
    t.string "cidade"
    t.string "estado"
    t.string "profissao"
    t.string "empresa"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["nome"], name: "index_users_on_nome"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role", "cpf"], name: "index_users_on_role_and_cpf"
    t.index ["role", "email"], name: "index_users_on_role_and_email"
    t.index ["role", "nome"], name: "index_users_on_role_and_nome"
    t.index ["role"], name: "index_users_on_role"
  end
end
