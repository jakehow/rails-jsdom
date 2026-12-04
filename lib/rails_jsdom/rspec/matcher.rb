module RailsJsdom
  module RSpec
    class Matcher # :nodoc:
      include ::RSpec::Matchers::Composable

      attr_reader :failure_message
      alias_method :failure_message_when_negated, :failure_message

      def initialize(name, assertion, refutation, arguments, options)
        @name = name
        @assertion = assertion
        @refutation = refutation
        @arguments = arguments
        @options = options
      end

      def matches?(actual)
        passes?(actual, @assertion)
      end

      def does_not_match?(actual)
        passes?(actual, @refutation)
      end

      def description
        [ @name.to_s.tr("_", " "), *@arguments.map(&:inspect), *@options.map { |key, value| "#{key}: #{value.inspect}" } ].join(" ")
      end

      private

      def passes?(actual, assertion)
        actual.public_send(assertion, *@arguments, **@options)
        true
      rescue Minitest::Assertion => failure
        @failure_message = failure.message
        false
      end
    end
  end
end
