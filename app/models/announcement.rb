class Announcement < ApplicationRecord
  TARGET_TYPES = %w[whole_school classrooms students].freeze

  belongs_to :school
  has_many :announcement_classrooms, dependent: :destroy
  has_many :classrooms, through: :announcement_classrooms
  has_many :announcement_students, dependent: :destroy
  has_many :students, through: :announcement_students
  has_many :announcement_deliveries, dependent: :destroy

  enum status: {
    draft: 0,
    processing: 1,
    sent: 2
  }, _default: :draft

  validates :title, :content, presence: true
  validates :target_type, inclusion: { in: TARGET_TYPES }

  def stats
    total = announcement_deliveries.count
    read = announcement_deliveries.read.count
    unread = total - read
    percentage = total.zero? ? 0.0 : ((read.to_f / total) * 100).round(2)

    {
      total_recipients: total,
      read_count: read,
      unread_count: unread,
      read_percentage: percentage
    }
  end
end
