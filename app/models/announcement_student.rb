class AnnouncementStudent < ApplicationRecord
  belongs_to :announcement
  belongs_to :student

  validates :student_id, uniqueness: { scope: :announcement_id }
end
