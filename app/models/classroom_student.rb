class ClassroomStudent < ApplicationRecord
  belongs_to :classroom
  belongs_to :student

  validates :student_id, uniqueness: { scope: :classroom_id }
end
