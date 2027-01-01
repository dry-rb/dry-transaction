# frozen_string_literal: true

module Dry
  module Transaction
    # @api private
    class Callable
      def self.[](callable)
        if callable.is_a?(self)
          callable
        elsif callable.nil?
          nil
        else
          new(callable)
        end
      end

      attr_reader :operation, :arity

      def initialize(operation)
        @operation = case operation
                     when Proc, Method
                       operation
                     else
                       operation.method(:call)
                     end

        @arity = @operation.arity
        # Double-splatting a positional hash would pass a copy to the operation.
        @accepts_keywords = @operation.parameters.any? { |type, _| %i[key keyreq keyrest].include?(type) }
      end

      def call(*args, &block)
        if arity.zero?
          operation.(&block)
        elsif @accepts_keywords && args.last.instance_of?(Hash) && !args.last.empty?
          *prefix, last = args
          operation.(*prefix, **last, &block)
        else
          operation.(*args, &block)
        end
      end
    end
  end
end
