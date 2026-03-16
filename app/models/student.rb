class Student < ApplicationRecord
  has_many :classroom_students, dependent: :destroy
  has_many :classrooms, through: :classroom_students
  has_many :guardian_students, dependent: :destroy
  has_many :guardians, through: :guardian_students
  has_many :announcement_students, dependent: :destroy
  has_many :announcements, through: :announcement_students
  has_many :announcement_deliveries, dependent: :destroy

  validates :full_name, :registration_number, presence: true
  validates :registration_number, uniqueness: true
end
