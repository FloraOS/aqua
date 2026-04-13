# frozen_string_literal: true

require "rexml/document"
require "rexml/formatters/pretty"
require "pathname"

module Aqua
  ##
  # Configuration
  class Config
    CONFIG_FILENAME = "aqua.xml"

    ###
    # Attributes
    # Root directory of the project
    #
    attr_reader :root_dir
    #
    # URL of the fork root
    attr_reader :fork_root_url
    ##
    # Modules with custom commands
    attr_reader :aqua_modules

    def initialize(root_dir:, fork_root_url:, aqua_modules: [])
      @root_dir     = Pathname.new(root_dir) if root_dir
      @fork_root_url = fork_root_url
      @aqua_modules  = aqua_modules
    end

    ##
    # Deserialize from XML file
    # Expected format:
    #
    # <?xml version="1.0" encoding="UTF-8"?>
    # <aqua>
    #   <root-dir>/home/ania/android/floraos</root-dir>
    #   <fork-root-url>https://github.com/floraos</fork-root-url>
    #   <modules>
    #     <module path="/some/path/aqua/commands/hello"/>
    #     <module path="/some/path/aqua/commands/world"/>
    #   </modules>
    # </aqua>
    #
    def self.from_xml(abs_path)
      doc  = REXML::Document.new(File.read(abs_path))
      root = doc.elements["aqua"]

      root_dir      = root.elements["root-dir"]&.text&.strip
      fork_root_url = root.elements["fork-root-url"]&.text&.strip

      raise ArgumentError, "missing <root-dir>"      if root_dir.nil?
      raise ArgumentError, "missing <fork-root-url>" if fork_root_url.nil?

      aqua_modules = root.elements.collect("modules/module") do |el|
        el.attributes["path"].tap do |path|
          raise ArgumentError, "module missing path attribute" if path.nil?
        end
      end

      new(root_dir: root_dir, fork_root_url: fork_root_url, aqua_modules: aqua_modules)
    end

    ##
    # Serialize to XML document
    #
    def to_xml
      doc  = REXML::Document.new
      doc << REXML::XMLDecl.new("1.0", "UTF-8")

      root = REXML::Element.new("aqua")

      root.add_element("root-dir").text      = root_dir.to_s
      root.add_element("fork-root-url").text = fork_root_url

      unless aqua_modules.empty?
        modules_el = root.add_element("modules")
        aqua_modules.each do |path|
          modules_el.add_element("module").add_attribute("path", path)
        end
      end

      doc.add_element(root)
      doc
    end

    ##
    # Write config to disk
    #
    def save!(dir = root_dir)
      formatter = REXML::Formatters::Pretty.new(2)
      formatter.compact = true
      File.open(Pathname.new(dir) / CONFIG_FILENAME, "w") do |f|
        formatter.write(to_xml, f)
      end
    end

    def self.default
      aqua_root = Pathname.new(__dir__).expand_path.parent.parent
      new(root_dir: nil, fork_root_url: nil, aqua_modules: [aqua_root / "aquaflow"])
    end

    ##
    # Load config by walking up from cwd, same heuristic as aosp_root
    #
    def self.find_and_load
      path = Pathname.pwd
      until path.root?
        candidate = path / CONFIG_FILENAME
        return from_xml(candidate) if candidate.file?
        path = path.parent
      end
      raise RuntimeError, "aqua.xml not found in any parent directory"
    end
  end
end
