class CreateAnnouncementDeliveries < ActiveRecord::Migration[7.1]
  def change
    create_table :announcement_deliveries do |t|
      t.references :announcement, null: false, foreign_key: true
      t.references :guardian, null: false, foreign_key: true
      t.references :student, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.datetime :read_at

      t.timestamps
    end

    add_index :announcement_deliveries, [:announcement_id, :guardian_id, :student_id], unique: true, name: "idx_announcement_delivery_unique"
    add_index :announcement_deliveries, [:announcement_id, :status], name: "idx_announcement_delivery_stats"
    add_index :announcement_deliveries, [:guardian_id, :status], name: "idx_guardian_delivery_inbox"
  end
end
