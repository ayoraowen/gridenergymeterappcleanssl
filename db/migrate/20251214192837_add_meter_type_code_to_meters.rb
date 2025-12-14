class AddMeterTypeCodeToMeters < ActiveRecord::Migration[8.0]
  def change
    add_column :meters, :meter_type_code, :string
  end
end
