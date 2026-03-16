class AnnouncementsController < ApplicationController
  before_action :set_announcement, only: [:show, :update, :destroy, :send_announcement, :stats]

  def index
    announcements = current_school.announcements.order(created_at: :desc)
    render json: announcements.map { |item| announcement_payload(item, include_stats: false) }
  end

  def show
    render json: announcement_payload(@announcement, include_stats: true)
  end

  def create
    announcement = current_school.announcements.new(announcement_params)

    Announcement.transaction do
      announcement.save!
      apply_targets!(announcement)
      announcement.save!
    end

    render json: announcement_payload(announcement, include_stats: false), status: :created
  rescue ArgumentError => e
    render json: { error: e.message }, status: :unprocessable_entity
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.record.errors.full_messages }, status: :unprocessable_entity
  end

  def update
    Announcement.transaction do
      @announcement.assign_attributes(announcement_params)
      @announcement.save!
      apply_targets!(@announcement)
      @announcement.save!
    end

    render json: announcement_payload(@announcement, include_stats: false)
  rescue ArgumentError => e
    render json: { error: e.message }, status: :unprocessable_entity
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.record.errors.full_messages }, status: :unprocessable_entity
  end

  def destroy
    @announcement.destroy!
    head :no_content
  end

  def send_announcement
    if @announcement.sent? || @announcement.processing?
      return render json: { error: "Announcement is already sent or processing" }, status: :unprocessable_entity
    end

    @announcement.update!(status: :processing)
    ProcessAnnouncementJob.perform_later(@announcement.id)

    render json: { message: "Announcement queued for delivery processing", status: @announcement.status }, status: :accepted
  end

  def stats
    render json: @announcement.stats
  end

  private

  def set_announcement
    @announcement = current_school.announcements.find(params[:id])
  end

  def announcement_params
    params.require(:announcement).permit(:title, :content, :attachment_url, :target_type)
  end

  def target_params
    params.fetch(:announcement, {}).permit(classroom_ids: [], student_ids: [])
  end

  def apply_targets!(announcement)
    resolver = AnnouncementRecipientResolver.new(
      announcement: announcement,
      target_type: announcement.target_type,
      classroom_ids: target_params[:classroom_ids],
      student_ids: target_params[:student_ids]
    )

    resolver.call
  end

  def announcement_payload(announcement, include_stats:)
    payload = {
      id: announcement.id,
      school_id: announcement.school_id,
      title: announcement.title,
      content: announcement.content,
      attachment_url: announcement.attachment_url,
      status: announcement.status,
      target_type: announcement.target_type,
      classroom_ids: announcement.classroom_ids,
      student_ids: announcement.student_ids,
      sent_at: announcement.sent_at,
      created_at: announcement.created_at,
      updated_at: announcement.updated_at
    }

    payload[:stats] = announcement.stats if include_stats
    payload
  end
end
