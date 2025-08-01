class AddAdditionalFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :telefone, :string
    add_column :users, :data_nascimento, :date
    add_column :users, :endereco, :string
    add_column :users, :cidade, :string
    add_column :users, :estado, :string
    add_column :users, :profissao, :string
    add_column :users, :empresa, :string
  end
end
