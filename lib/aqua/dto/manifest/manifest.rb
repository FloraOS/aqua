# frozen_string_literal: true

require 'rexml/document'
require 'pathname'

require 'aqua/dto/manifest/manifest_entry'

module Aqua

  class Manifest
    attr_reader :abs_path
    attr_accessor :entries

    def initialize(abs_path, entries = [])
      @abs_path = abs_path
      @entries = entries
    end

    def self.from_xml(abs_path)
      doc     = REXML::Document.new(File.read(abs_path))
      entries = doc.elements.collect("manifest/project") do |el|
        Aqua::Manifest::Entry.from_xml(el)
      end
      new(abs_path, entries)
    end

    def to_xml
      doc = REXML::Document.new
      doc << REXML::XMLDecl.new("1.0", "UTF-8")

      root = REXML::Element.new("manifest")
      entries.each { |entry| root.add_element(entry.to_xml) }
      doc.add_element(root)

      doc
    end

    def save!
      formatter = REXML::Formatters::Pretty.new(2)
      formatter.compact = true
      File.open(abs_path, "w") do |f|
        formatter.write(to_xml, f)
      end
    end
  end
end
