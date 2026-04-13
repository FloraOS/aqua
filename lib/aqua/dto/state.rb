# frozen_string_literal: true

module Aqua
  class State
    attr_reader :n_proc, :command, :args

    def initialize(command, args)
      @n_proc = `nproc`.to_i
      @command = command
      @args = args
    end
  end
end
