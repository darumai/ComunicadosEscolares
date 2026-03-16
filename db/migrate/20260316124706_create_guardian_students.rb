class CreateGuardianStudents < ActiveRecord::Migration[7.1]
  def change
    create_table :guardian_students do |t|
      t.references :guardian, null: false, foreign_key: true
      t.references :student, null: false, foreign_key: true
      t.string :relationship, null: false

      t.timestamps
    end

    add_index :guardian_students, [:guardian_id, :student_id], unique: true
    add_index :guardian_students, [:student_id, :guardian_id]
  end
end
