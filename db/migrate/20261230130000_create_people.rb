class CreatePeople < ActiveRecord::Migration[8.1]
  def change
    create_table :people do |t|
      t.string :name, null: false
      t.string :sex, null: false
      t.integer :age, null: false
      t.string :country, null: false
      t.string :city, null: false

      t.timestamps
    end
  end
end
