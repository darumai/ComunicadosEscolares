class CreateStudents < ActiveRecord::Migration[7.1]
  def change
    create_table :students do |t|
      t.string :full_name, null: false
      t.string :registration_number, null: false

      t.timestamps
    end

    add_index :students, :registration_number, unique: true
    add_index :students, :full_name
  end
end
