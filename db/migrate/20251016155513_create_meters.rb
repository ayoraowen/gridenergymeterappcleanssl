class CreateMeters < ActiveRecord::Migration[8.0]
  def change
    create_table :meters do |t|
      t.string :brand
      t.string :model
      t.string :connection_type
      t.string :features

      t.timestamps
    end
  end
end
