class GuardianStudent < ApplicationRecord
  belongs_to :guardian
  belongs_to :student

  validates :relationship, presence: true
  validates :student_id, uniqueness: { scope: :guardian_id }
end
