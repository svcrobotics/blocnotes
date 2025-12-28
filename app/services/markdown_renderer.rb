# frozen_string_literal: true

require "commonmarker"

class MarkdownRenderer
  DEFAULT_OPTS = %i[
    DEFAULT
    TABLE
    STRIKETHROUGH
    AUTOLINK
  ].freeze

  DEFAULT_EXTS = %i[
    table
    strikethrough
    autolink
  ].freeze

  def self.to_html(markdown)
    md = markdown.to_s
    return "" if md.strip.empty?

    renderer = pick_renderer

    if renderer.respond_to?(:render_html)
      # API "CommonMarker.render_html"
      renderer.render_html(md, DEFAULT_OPTS, DEFAULT_EXTS)

    elsif renderer.respond_to?(:to_html)
      # API alternative (souvent "Commonmarker.to_html")
      renderer.to_html(md)

    elsif renderer.respond_to?(:render_doc) && renderer.respond_to?(:render_html) == false
      # Dernier recours: render_doc -> to_html si dispo
      doc = renderer.render_doc(md, DEFAULT_OPTS, DEFAULT_EXTS)
      if doc.respond_to?(:to_html)
        doc.to_html
      else
        raise "CommonMarker/Commonmarker: API inconnue (doc sans to_html)"
      end

    else
      raise "CommonMarker/Commonmarker: API inconnue (méthodes: #{renderer.methods.grep(/render|html|to_/).sort.join(", ")})"
    end
  end

  def self.pick_renderer
    return ::CommonMarker if defined?(::CommonMarker)
    return ::Commonmarker if defined?(::Commonmarker)

    raise "Ni CommonMarker ni Commonmarker n'est défini après require 'commonmarker'"
  end

  private_class_method :pick_renderer
end
