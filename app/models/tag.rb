class Tag < ApplicationRecord
  has_many :note_tags, dependent: :destroy
  has_many :notes, through: :note_tags

  before_validation :normalize!

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :slug, presence: true, uniqueness: { case_sensitive: false }

  private

  def normalize!
    self.name = name.to_s.strip
    self.slug = name.to_s.strip.parameterize
  end
end
