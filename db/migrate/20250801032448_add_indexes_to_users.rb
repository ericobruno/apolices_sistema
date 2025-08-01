class AddIndexesToUsers < ActiveRecord::Migration[8.0]
  def change
    # Índices para busca de clientes (apenas se não existirem)
    add_index :users, :role unless index_exists?(:users, :role)
    add_index :users, :nome unless index_exists?(:users, :nome)
    # add_index :users, :email unless index_exists?(:users, :email) # Já existe
    # add_index :users, :cpf unless index_exists?(:users, :cpf) # Já existe
    
    # Índices compostos para busca eficiente
    add_index :users, [:role, :nome] unless index_exists?(:users, [:role, :nome])
    add_index :users, [:role, :email] unless index_exists?(:users, [:role, :email])
    add_index :users, [:role, :cpf] unless index_exists?(:users, [:role, :cpf])
  end
end
