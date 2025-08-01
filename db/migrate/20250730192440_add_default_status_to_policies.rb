class AddDefaultStatusToPolicies < ActiveRecord::Migration[8.0]
  def change
    change_column_default :policies, :status, from: nil, to: 'ativa'
  end
end
