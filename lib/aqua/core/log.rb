# frozen_string_literal: true

module Aqua
  ##
  # Message system consistent with AOSP build system conventions.
  # Mirrors make/core/definitions.mk pretty-printing style.
  #
  module Log
    ##
    # ANSI color codes
    #
    module Color
      RESET   = "\e[0m"
      BOLD    = "\e[1m"
      RED     = "\e[1;31m"
      YELLOW  = "\e[1;33m"
      CYAN    = "\e[1;36m"
      WHITE   = "\e[1;37m"
      GREEN   = "\e[1;32m"
    end

    ##
    # Log levels, ordered by severity
    #
    LEVELS = %i[verbose info notice warning error fatal].freeze

    class << self
      ##
      # Current minimum log level — anything below is suppressed
      #
      attr_writer :level
      attr_writer :output
      attr_writer :error_output

      def level
        @level ||= :info
      end

      def output
        @output ||= $stdout
      end

      def error_output
        @error_output ||= $stderr
      end

      ##
      # AOSP style: "  ACTION  target"
      # e.g. Log.action("SYNCING", "frameworks/base")
      #
      def action(verb, target = nil)
        verb_str   = colorize(verb.to_s.upcase.ljust(10), Color::GREEN)
        target_str = target ? colorize(target.to_s, Color::WHITE) : ""
        write(output, "#{verb_str} #{target_str}".rstrip)
      end

      ##
      # Verbose: suppressed unless level == :verbose
      #
      def verbose(msg)
        emit(:verbose, colorize("V", Color::CYAN), msg, output)
      end

      ##
      # Info: general progress messages
      #
      def info(msg)
        emit(:info, colorize("I", Color::BOLD), msg, output)
      end

      ##
      # Notice: notable but non-critical events
      #
      def notice(msg)
        emit(:notice, colorize("N", Color::GREEN), msg, output)
      end

      ##
      # Warning: AOSP style "warning: ..."
      #
      def warning(msg)
        emit(:warning, colorize("W", Color::YELLOW), msg, output)
      end

      ##
      # Error: AOSP style "error: ..."
      #
      def error(msg)
        emit(:error, colorize("E", Color::RED), msg, error_output)
      end

      ##
      # Fatal: print error and abort, mirrors AOSP $(error ...) which stops make
      #
      def fatal(msg)
        emit(:fatal, colorize("F", Color::RED), msg, error_output)
        exit(1)
      end

      ##
      # Separator, mirrors AOSP build start/end banners
      # e.g. "============================================"
      #
      def banner(msg)
        border = colorize("=" * 60, Color::CYAN)
        write(output, border)
        write(output, colorize("  #{msg}", Color::BOLD))
        write(output, border)
      end

      private

      def emit(level, prefix, msg, stream)
        return unless enabled?(level)

        write(stream, "#{prefix}: #{msg}")
      end

      def write(stream, line)
        stream.puts(line)
      end

      def enabled?(level)
        LEVELS.index(level) >= LEVELS.index(self.level)
      end

      def colorize(str, color)
        return str unless tty?

        "#{color}#{str}#{Color::RESET}"
      end

      def tty?
        output.respond_to?(:isatty) && output.isatty
      end
    end
  end
end