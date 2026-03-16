class CreateAnnouncementStudents < ActiveRecord::Migration[7.1]
  def change
    create_table :announcement_students do |t|
      t.references :announcement, null: false, foreign_key: true
      t.references :student, null: false, foreign_key: true

      t.timestamps
    end

    add_index :announcement_students, [:announcement_id, :student_id], unique: true, name: "idx_announcement_student_unique"
    add_index :announcement_students, [:student_id, :announcement_id], name: "idx_student_announcement_lookup"
  end
end
