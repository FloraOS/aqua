# frozen_string_literal: true

require 'aqua/dto/state'
require 'aqua/dto/config'
require 'aqua/core/log'

module Aqua
  module Dispatcher
    def self.initialize
      Log.info('Initializing Aqua dispatcher')
      begin
        @config = Aqua::Config.find_and_load
      rescue RuntimeError
        Log.info('aqua.xml not found, no commands beyond init would work')
        @config = Aqua::Config.default
      end
      @state = Aqua::State.new(ARGV[0], ARGV[1..])
      CommandRegistry.discover!(@config)
    end

    def self.run
      CommandRegistry.fetch(@state.command).new.execute(@config, @state)
      0
    end

    class << self
      attr_reader :config
    end
  end
end
