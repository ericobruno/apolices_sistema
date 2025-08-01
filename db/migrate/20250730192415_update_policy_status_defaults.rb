class UpdatePolicyStatusDefaults < ActiveRecord::Migration[8.0]
  def up
    # Update any policies with nil status to 'ativa'
    Policy.where(status: nil).update_all(status: 'ativa')
  end

  def down
    # This migration cannot be safely reversed
    # as we don't know which policies originally had nil status
  end
end
