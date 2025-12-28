class Task < ApplicationRecord
  enum :status, { todo: 0, doing: 1, done: 2 }
  enum :priority, { high: 0, medium: 1, low: 2 }

  belongs_to :project

  validates :title, presence: true
  validates :progress, inclusion: { in: 0..100 }

  scope :ordered, -> { order(:position, :created_at) }
end
