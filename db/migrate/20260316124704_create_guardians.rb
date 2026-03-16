class CreateGuardians < ActiveRecord::Migration[7.1]
  def change
    create_table :guardians do |t|
      t.string :full_name, null: false
      t.string :phone, null: false
      t.string :email, null: false

      t.timestamps
    end

    add_index :guardians, :email
    add_index :guardians, :phone
  end
end
