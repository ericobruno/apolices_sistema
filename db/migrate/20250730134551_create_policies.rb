class CreatePolicies < ActiveRecord::Migration[8.0]
  def change
    create_table :policies do |t|
      t.string :numero
      t.integer :cliente_id
      t.date :inicio_vigencia
      t.date :fim_vigencia
      t.string :status
      t.decimal :valor
      t.decimal :premio
      t.string :tipo_cobertura

      t.timestamps
    end
  end
end
