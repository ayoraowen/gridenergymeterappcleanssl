class AddYearOfManufactureToMeters < ActiveRecord::Migration[8.0]
  def change
    add_column :meters, :year_of_manufacture, :integer
  end
end
