# frozen_string_literal: true

# frozen_string_literal: true
require 'aqua/core/command_loader'
module Aqua
  ##
  # Holds all discovered commands, keyed by command_name.
  #
  module CommandRegistry
    @commands = {}

    class << self
      def register(command)
        name = command.command_name
        Log.warning("overwriting existing command: #{name}") if @commands.key?(name)
        @commands[name] = command
      end

      def fetch(name)
        @commands.fetch(name) { Log.fatal("unknown command: #{name}") }
      end

      def all
        @commands.values
      end

      ##
      # Load all commands from config modules list and register them
      #
      def discover!(config)
        config.aqua_modules.each do |mod_path|
          commands_dir = Pathname.new(mod_path) / "commands"
          CommandLoader.load_from(commands_dir).each { |cmd| register(cmd) }
        end
      end
    end
  end
end
