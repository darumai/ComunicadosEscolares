class Classroom < ApplicationRecord
  belongs_to :school
  has_many :classroom_students, dependent: :destroy
  has_many :students, through: :classroom_students
  has_many :announcement_classrooms, dependent: :destroy
  has_many :announcements, through: :announcement_classrooms

  validates :name, :grade, presence: true
end
