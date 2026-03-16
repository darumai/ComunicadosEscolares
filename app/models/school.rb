class School < ApplicationRecord
  has_many :classrooms, dependent: :destroy
  has_many :announcements, dependent: :destroy

  validates :name, presence: true
end
