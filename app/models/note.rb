class Note < ApplicationRecord
  enum :status, { draft: 0, published: 1 }

  has_many :note_tags, dependent: :destroy
  has_many :tags, through: :note_tags

  validates :title, presence: true

  before_save :render_markdown

  # --- Tag input (CSV) ---
  def tags_csv
    tags.order(:name).pluck(:name).join(", ")
  end

  def tags_csv=(value)
    @tags_csv_input = value
  end

  after_save :sync_tags_from_csv_input

  def body_html_rendered
    body_html.presence || MarkdownRenderer.to_html(body_md)
  end

  private

  def render_markdown
    self.body_html = MarkdownRenderer.to_html(body_md)
  end

  def sync_tags_from_csv_input
    return if @tags_csv_input.nil?

    names = @tags_csv_input.to_s.split(/[,\n]/).map { |s| s.strip }.reject(&:blank?)
    names = names.map { |n| n.gsub(/\s+/, " ") }
    names = names.uniq { |n| n.downcase }

    new_tags = names.map do |n|
      Tag.where("lower(name) = ?", n.downcase).first_or_create!(name: n)
    end

    self.tags = new_tags
  ensure
    @tags_csv_input = nil
  end
end
