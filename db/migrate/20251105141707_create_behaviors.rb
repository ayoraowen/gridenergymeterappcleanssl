class CreateBehaviors < ActiveRecord::Migration[8.0]
  def change
    create_table :behaviors do |t|
      t.references :meter, null: false, foreign_key: true
      t.string :title
      t.text :description
      t.text :symptoms
      t.text :solutions
      t.string :reported_by

      t.timestamps
    end
  end
end
