class AnnouncementRecipientResolver
  TARGET_TYPES = %w[whole_school classrooms students].freeze

  def initialize(announcement:, target_type:, classroom_ids: [], student_ids: [])
    @announcement = announcement
    @school = announcement.school
    @target_type = target_type
    @classroom_ids = Array(classroom_ids).map(&:to_i).uniq
    @student_ids = Array(student_ids).map(&:to_i).uniq
  end

  def call
    validate_target_type!

    case @target_type
    when "whole_school"
      students_from_whole_school
    when "classrooms"
      students_from_classrooms
    when "students"
      students_from_explicit_list
    end
  end

  private

  def validate_target_type!
    return if TARGET_TYPES.include?(@target_type)

    raise ArgumentError, "target_type must be one of: #{TARGET_TYPES.join(', ')}"
  end

  def students_from_whole_school
    @announcement.classroom_ids = []
    @announcement.student_ids = []

    Student.joins(:classrooms)
           .where(classrooms: { school_id: @school.id })
           .distinct
  end

  def students_from_classrooms
    if @classroom_ids.empty?
      raise ArgumentError, "classroom_ids is required when target_type is classrooms"
    end

    valid_classroom_ids = @school.classrooms.where(id: @classroom_ids).pluck(:id)
    raise ArgumentError, "No valid classroom_ids found for this school" if valid_classroom_ids.empty?

    @announcement.classroom_ids = valid_classroom_ids
    @announcement.student_ids = []

    Student.joins(:classroom_students)
           .where(classroom_students: { classroom_id: valid_classroom_ids })
           .distinct
  end

  def students_from_explicit_list
    if @student_ids.empty?
      raise ArgumentError, "student_ids is required when target_type is students"
    end

    valid_student_ids = Student.joins(:classrooms)
                               .where(id: @student_ids, classrooms: { school_id: @school.id })
                               .distinct
                               .pluck(:id)
    raise ArgumentError, "No valid student_ids found for this school" if valid_student_ids.empty?

    @announcement.classroom_ids = []
    @announcement.student_ids = valid_student_ids

    Student.where(id: valid_student_ids)
  end
end
