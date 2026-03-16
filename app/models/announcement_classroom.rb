class AnnouncementClassroom < ApplicationRecord
  belongs_to :announcement
  belongs_to :classroom

  validates :classroom_id, uniqueness: { scope: :announcement_id }
end
