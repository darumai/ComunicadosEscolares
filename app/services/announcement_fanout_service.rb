class AnnouncementFanoutService
  BATCH_SIZE = 1_000

  def initialize(announcement:)
    @announcement = announcement
  end

  def call
    student_scope.in_batches(of: BATCH_SIZE) do |batch|
      student_ids = batch.pluck(:id)
      rows = build_rows(student_ids)
      next if rows.empty?

      AnnouncementDelivery.insert_all(rows, unique_by: :idx_announcement_delivery_unique)
    end

    @announcement.update!(status: :sent, sent_at: Time.current)
  end

  private

  def student_scope
    case @announcement.target_type
    when "whole_school"
      Student.joins(:classrooms)
             .where(classrooms: { school_id: @announcement.school_id })
             .distinct
    when "classrooms"
      Student.joins(:classroom_students)
             .where(classroom_students: { classroom_id: @announcement.classroom_ids })
             .distinct
    when "students"
      Student.where(id: @announcement.student_ids)
    else
      Student.none
    end
  end

  def build_rows(student_ids)
    now = Time.current
    guardian_pairs = GuardianStudent.where(student_id: student_ids).pluck(:guardian_id, :student_id).uniq

    guardian_pairs.map do |guardian_id, student_id|
      {
        announcement_id: @announcement.id,
        guardian_id: guardian_id,
        student_id: student_id,
        status: AnnouncementDelivery.statuses[:unread],
        read_at: nil,
        created_at: now,
        updated_at: now
      }
    end
  end
end
