class Project < ApplicationRecord
  enum :status, { active: 0, archived: 1 }

  validates :name, presence: true

  has_many :tasks, dependent: :destroy

end
