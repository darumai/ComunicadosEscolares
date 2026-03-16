class CreateClassroomStudents < ActiveRecord::Migration[7.1]
  def change
    create_table :classroom_students do |t|
      t.references :classroom, null: false, foreign_key: true
      t.references :student, null: false, foreign_key: true

      t.timestamps
    end

    add_index :classroom_students, [:classroom_id, :student_id], unique: true
    add_index :classroom_students, [:student_id, :classroom_id]
  end
end
