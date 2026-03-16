class AnnouncementDelivery < ApplicationRecord
  belongs_to :announcement
  belongs_to :guardian
  belongs_to :student

  enum status: {
    unread: 0,
    read: 1
  }, _default: :unread

  validates :student_id, uniqueness: { scope: [:announcement_id, :guardian_id] }
end
