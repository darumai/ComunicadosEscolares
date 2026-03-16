class AnnouncementDeliveriesController < ApplicationController
  def index
    deliveries = current_guardian.announcement_deliveries.includes(:announcement, :student).order(created_at: :desc)
    render json: deliveries.map { |delivery| delivery_payload(delivery) }
  end

  def read
    delivery = current_guardian.announcement_deliveries.find(params[:id])

    delivery.update!(
      status: :read,
      read_at: (delivery.read_at || Time.current)
    )

    render json: delivery_payload(delivery)
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.record.errors.full_messages }, status: :unprocessable_entity
  end

  private

  def delivery_payload(delivery)
    {
      id: delivery.id,
      status: delivery.status,
      read_at: delivery.read_at,
      announcement: {
        id: delivery.announcement.id,
        title: delivery.announcement.title,
        content: delivery.announcement.content,
        attachment_url: delivery.announcement.attachment_url,
        sent_at: delivery.announcement.sent_at
      },
      student: {
        id: delivery.student.id,
        full_name: delivery.student.full_name,
        registration_number: delivery.student.registration_number
      }
    }
  end
end
