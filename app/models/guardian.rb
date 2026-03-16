class Guardian < ApplicationRecord
  has_many :guardian_students, dependent: :destroy
  has_many :students, through: :guardian_students
  has_many :announcement_deliveries, dependent: :destroy

  validates :full_name, :phone, :email, presence: true
end
