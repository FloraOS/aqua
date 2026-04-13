# frozen_string_literal: true

module Aqua
  ##
  # Discovers and loads command modules from a given directory.
  # Each command lives in its own subdirectory with a command.rb entry point:
  #
  #   /path/to/commands/
  #   └── hello/
  #       ├── command.rb      # must include Aqua::Command
  #       └── lib/            # optional, added to $LOAD_PATH
  #
  module CommandLoader
    COMMAND_FILENAME = "command.rb"
    LIB_DIRNAME      = "lib"

    class << self
      ##
      # Discover and load all commands from a directory.
      # Returns an array of loaded Class/Module objects including Aqua::Command.
      #
      def load_from(commands_dir)
        Log.info("Loading commands from #{commands_dir}")
        dir = Pathname.new(commands_dir)

        unless dir.directory?
          Log.warning("commands directory not found: #{dir}")
          return []
        end

        dir.each_child.filter_map do |subdir|
          next unless subdir.directory?

          load_command(subdir)
        end
      end

      private

      ##
      # Attempt to load a single command from its subdirectory.
      # Returns the loaded command constant or nil on failure.
      #
      def load_command(subdir)
        command_file = subdir / COMMAND_FILENAME

        Log.info("Loading command from #{subdir}")

        unless command_file.file?
          Log.warning("skipping #{subdir.basename} — no #{COMMAND_FILENAME} found")
          return nil
        end

        inject_lib_path(subdir)

        Log.action("LOADING", command_file.to_s)
        load command_file.to_s

        resolve_command_constant(command_file)
      end

      ##
      # Add lib/ sibling to $LOAD_PATH if it exists
      #
      def inject_lib_path(subdir)
        lib = subdir / LIB_DIRNAME
        return unless lib.directory?
        return if $LOAD_PATH.include?(lib.to_s)

        Log.verbose("adding to $LOAD_PATH: #{lib}")
        $LOAD_PATH.unshift(lib.to_s)
      end

      ##
      # After loading, find the constant that includes Aqua::Command.
      # Looks in Aqua:: namespace first, then top-level.
      #
      def resolve_command_constant(command_file)
        candidates = ObjectSpace.each_object(Module).select do |mod|
          mod.is_a?(Module)                     &&
            mod.include?(Aqua::Command)         &&
            mod.respond_to?(:command_name)
        end

        # prefer most recently defined — the one we just loaded
        const = candidates.max_by { |mod| mod.object_id }

        if const.nil?
          Log.warning("#{command_file} loaded but no Aqua::Command implementor found")
          return nil
        end

        Log.notice("registered command: #{const.command_name} (#{const})")
        const
      end
    end
  end
end