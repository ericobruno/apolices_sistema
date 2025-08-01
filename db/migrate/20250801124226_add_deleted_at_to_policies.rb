class AddDeletedAtToPolicies < ActiveRecord::Migration[8.0]
  def change
    add_column :policies, :deleted_at, :datetime
  end
end
