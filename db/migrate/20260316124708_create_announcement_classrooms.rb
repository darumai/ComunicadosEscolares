class CreateAnnouncementClassrooms < ActiveRecord::Migration[7.1]
  def change
    create_table :announcement_classrooms do |t|
      t.references :announcement, null: false, foreign_key: true
      t.references :classroom, null: false, foreign_key: true

      t.timestamps
    end

    add_index :announcement_classrooms, [:announcement_id, :classroom_id], unique: true, name: "idx_announcement_classroom_unique"
    add_index :announcement_classrooms, [:classroom_id, :announcement_id], name: "idx_classroom_announcement_lookup"
  end
end
