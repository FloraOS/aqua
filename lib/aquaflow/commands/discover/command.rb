# frozen_string_literal: true

require "aqua/core/command"
require "aqua/dto/config"

class DiscoverCommand
  include Aqua::Command

  def self.command_name
    "discover"
  end

  ##
  # aqua discover <module_path>
  #
  # Registers a new module directory into config iff:
  #   - the path exists
  #   - a commands/ subdirectory exists within it
  #
  def execute(config, state)
    module_path = state.args.first
    raise ArgumentError, "usage: discover <module_path>" if module_path.nil?

    mod = Pathname.new(module_path).expand_path

    validate!(mod)

    if config.aqua_modules.include?(mod.to_s)
      Log.notice("module already registered: #{mod}")
      return config
    end

    updated = Aqua::Config.new(
      root_dir:      config.root_dir,
      fork_root_url: config.fork_root_url,
      aqua_modules:  config.aqua_modules + [mod.to_s]
    )

    updated.save!
    Log.action("DISCOVERED", mod.to_s)

    updated
  end

  private

  def validate!(mod)
    unless mod.directory?
      Log.fatal("module path does not exist: #{mod}")
    end

    unless (mod / "commands").directory?
      Log.fatal("no commands/ subdirectory in: #{mod}")
    end
  end
end
