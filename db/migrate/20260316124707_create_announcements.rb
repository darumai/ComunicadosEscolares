class CreateAnnouncements < ActiveRecord::Migration[7.1]
  def change
    create_table :announcements do |t|
      t.references :school, null: false, foreign_key: true
      t.string :title, null: false
      t.text :content, null: false
      t.string :attachment_url
      t.integer :status, null: false, default: 0
      t.datetime :sent_at

      t.timestamps
    end

    add_index :announcements, [:school_id, :status]
    add_index :announcements, :created_at
  end
end
