class CreateClassrooms < ActiveRecord::Migration[7.1]
  def change
    create_table :classrooms do |t|
      t.references :school, null: false, foreign_key: true
      t.string :name, null: false
      t.string :grade, null: false

      t.timestamps
    end

    add_index :classrooms, [:school_id, :name]
    add_index :classrooms, [:school_id, :grade]
  end
end
