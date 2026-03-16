STUDENTS_COUNT = ENV.fetch("SEED_STUDENTS_COUNT", 10_000).to_i
GUARDIANS_COUNT = ENV.fetch("SEED_GUARDIANS_COUNT", 15_000).to_i
CLASSROOMS_COUNT = ENV.fetch("SEED_CLASSROOMS_COUNT", 50).to_i
SCHOOLS_COUNT = ENV.fetch("SEED_SCHOOLS_COUNT", 3).to_i

puts "Cleaning database..."
AnnouncementDelivery.delete_all
AnnouncementClassroom.delete_all
AnnouncementStudent.delete_all
Announcement.delete_all
GuardianStudent.delete_all
ClassroomStudent.delete_all
Guardian.delete_all
Student.delete_all
Classroom.delete_all
School.delete_all

puts "Creating schools and classrooms..."
schools = Array.new(SCHOOLS_COUNT) { |i| School.create!(name: "Escola #{i + 1}") }

classroom_rows = []
schools.each_with_index do |school, school_index|
  per_school = (CLASSROOMS_COUNT / SCHOOLS_COUNT)
  extra = school_index < (CLASSROOMS_COUNT % SCHOOLS_COUNT) ? 1 : 0

  (per_school + extra).times do |i|
    classroom_rows << {
      school_id: school.id,
      name: "Turma #{school_index + 1}-#{i + 1}",
      grade: "#{(i % 9) + 1} ano",
      created_at: Time.current,
      updated_at: Time.current
    }
  end
end
Classroom.insert_all!(classroom_rows)
classrooms = Classroom.order(:id).to_a
classroom_ids = classrooms.map(&:id)

puts "Creating #{STUDENTS_COUNT} students..."
student_rows = []
STUDENTS_COUNT.times do |i|
  student_rows << {
    full_name: "Aluno #{i + 1}",
    registration_number: format("MAT%06d", i + 1),
    created_at: Time.current,
    updated_at: Time.current
  }
end
Student.insert_all!(student_rows)
students = Student.order(:id).pluck(:id)

puts "Linking students to classrooms..."
classroom_student_rows = []
students.each do |student_id|
  primary_classroom = classroom_ids.sample
  classroom_student_rows << {
    classroom_id: primary_classroom,
    student_id: student_id,
    created_at: Time.current,
    updated_at: Time.current
  }

  next unless rand < 0.2

  secondary_classroom = (classroom_ids - [primary_classroom]).sample
  classroom_student_rows << {
    classroom_id: secondary_classroom,
    student_id: student_id,
    created_at: Time.current,
    updated_at: Time.current
  }
end
ClassroomStudent.insert_all!(classroom_student_rows, unique_by: :index_classroom_students_on_classroom_id_and_student_id)

puts "Creating #{GUARDIANS_COUNT} guardians..."
guardian_rows = []
GUARDIANS_COUNT.times do |i|
  guardian_rows << {
    full_name: "Responsavel #{i + 1}",
    phone: format("1199%07d", i + 1),
    email: "responsavel#{i + 1}@agendaedu.test",
    created_at: Time.current,
    updated_at: Time.current
  }
end
Guardian.insert_all!(guardian_rows)
guardian_ids = Guardian.order(:id).pluck(:id)

puts "Linking guardians to students..."
guardian_student_rows = []

students.each_with_index do |student_id, idx|
  primary_guardian_id = guardian_ids[idx % guardian_ids.length]
  guardian_student_rows << {
    guardian_id: primary_guardian_id,
    student_id: student_id,
    relationship: "mae",
    created_at: Time.current,
    updated_at: Time.current
  }

  next unless rand < 0.45

  secondary_guardian_id = guardian_ids.sample
  guardian_student_rows << {
    guardian_id: secondary_guardian_id,
    student_id: student_id,
    relationship: "pai",
    created_at: Time.current,
    updated_at: Time.current
  }
end

GuardianStudent.insert_all!(guardian_student_rows, unique_by: :index_guardian_students_on_guardian_id_and_student_id)

puts "Creating sent announcements and delivery logs..."
school = schools.first
school_classroom_ids = school.classrooms.limit(3).pluck(:id)
school_student_ids = Student.joins(:classrooms).where(classrooms: { school_id: school.id }).distinct.limit(80).pluck(:id)

announcement_a = Announcement.create!(
  school_id: school.id,
  title: "Comunicado geral da escola",
  content: "Reuniao de pais e mestres nesta sexta-feira.",
  attachment_url: "https://cdn.exemplo.com/comunicados/reuniao.pdf",
  target_type: "whole_school",
  status: :processing
)
AnnouncementFanoutService.new(announcement: announcement_a).call

announcement_b = Announcement.create!(
  school_id: school.id,
  title: "Comunicado por turmas",
  content: "Atualizacao do calendario de provas.",
  attachment_url: "https://cdn.exemplo.com/comunicados/provas.pdf",
  target_type: "classrooms",
  status: :processing
)
announcement_b.classroom_ids = school_classroom_ids
announcement_b.save!
AnnouncementFanoutService.new(announcement: announcement_b).call

announcement_c = Announcement.create!(
  school_id: school.id,
  title: "Comunicado individual",
  content: "Atendimento pedagogico individual agendado.",
  attachment_url: nil,
  target_type: "students",
  status: :processing
)
announcement_c.student_ids = school_student_ids
announcement_c.save!
AnnouncementFanoutService.new(announcement: announcement_c).call

delivery_ids = AnnouncementDelivery.where(announcement_id: [announcement_a.id, announcement_b.id]).limit(5_000).pluck(:id)
AnnouncementDelivery.where(id: delivery_ids).update_all(status: AnnouncementDelivery.statuses[:read], read_at: Time.current)

puts "Seed finished."
puts "Schools: #{School.count}"
puts "Classrooms: #{Classroom.count}"
puts "Students: #{Student.count}"
puts "Guardians: #{Guardian.count}"
puts "Announcements: #{Announcement.count}"
puts "Deliveries: #{AnnouncementDelivery.count}"
