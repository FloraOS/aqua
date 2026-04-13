# frozen_string_literal: true

require "aqua/core/command"
require "aqua/dto/config"

class InitCommand
  include Aqua::Command

  
  def self.command_name
    "init"
  end

  def execute(config, state)
    root_dir, fork_root_url = state.args

    if root_dir.nil? || fork_root_url.nil?
      raise ArgumentError, "usage: init <root_dir> <fork_root_url>"
    end

    config = Aqua::Config.new(
      root_dir: root_dir,
      fork_root_url: fork_root_url,
      aqua_modules: config.aqua_modules,
    )
    config.save!(root_dir)

    config
  end
end
