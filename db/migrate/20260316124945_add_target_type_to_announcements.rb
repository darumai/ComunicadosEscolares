class AddTargetTypeToAnnouncements < ActiveRecord::Migration[7.1]
  def change
    add_column :announcements, :target_type, :string, null: false, default: "whole_school"
    add_index :announcements, :target_type
  end
end
