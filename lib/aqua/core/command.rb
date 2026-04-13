# frozen_string_literal: true

module Aqua::Command
  def execute(_config, _state)
    raise NotImplementedError, "execute method must be implemented by subclasses"
  end

  def self.command_name
    raise NotImplementedError, "name method must be implemented by subclasses"
  end
end
