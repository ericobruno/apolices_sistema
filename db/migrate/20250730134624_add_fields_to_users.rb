class AddFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :nome, :string
    add_column :users, :cpf, :string
    add_column :users, :role, :integer
  end
end
