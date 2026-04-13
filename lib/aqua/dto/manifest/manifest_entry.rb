# frozen_string_literal: true

module Aqua
  class ManifestEntry
    REQUIRED = %i[name path].freeze
    OPTIONAL = %i[remote branch revision groups sync_j clone_depth].freeze
    ALL      = (REQUIRED + OPTIONAL).freeze

    attr_accessor(*ALL)

    def initialize(**kwargs)
      ALL.each { |attr| send(:"#{attr}=", kwargs[attr]) }
      validate!
    end

    def self.from_xml(element)
      new(**ALL.each_with_object({}) do |attr, h|
        val = element.attributes[attr.to_s.tr("_", "-")]
        h[attr] = val unless val.nil?
      end)
    end

    def to_xml
      el = REXML::Element.new("project")
      ALL.each do |attr|
        val = send(attr)
        el.add_attribute(attr.to_s.tr("_", "-"), val) unless val.nil?
      end
      el
    end

    def to_s
      "#<Aqua::Manifest::Entry name=#{name} path=#{path} remote=#{remote} branch=#{branch}>"
    end

    def ==(other)
      other.is_a?(Entry) && name == other.name && path == other.path
    end

    private

    def validate!
      REQUIRED.each do |attr|
        raise ArgumentError, "missing required attribute: #{attr}" if send(attr).nil?
      end
    end
  end
end
