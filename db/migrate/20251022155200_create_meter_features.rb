class CreateMeterFeatures < ActiveRecord::Migration[8.0]
  def change
    create_table :meter_features do |t|
      t.string :feature

      t.timestamps
    end
  end
end
