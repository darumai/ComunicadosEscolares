class ProcessAnnouncementJob < ApplicationJob
  queue_as :default

  def perform(announcement_id)
    announcement = Announcement.find(announcement_id)
    AnnouncementFanoutService.new(announcement: announcement).call
  rescue StandardError
    announcement&.update(status: :draft)
    raise
  end
end
