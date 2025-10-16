class AddUserToMeters < ActiveRecord::Migration[8.0]
  def change
    add_reference :meters, :user, null: false, foreign_key: true
  end
end
