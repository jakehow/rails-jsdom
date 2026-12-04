module RailsJsdom
  module RSpec
    # The behaviour of an interaction spec. It is a request spec that includes
    # RailsJsdom::TestHelper and RailsJsdom::RSpec::Matchers.
    module ExampleGroup
      extend ActiveSupport::Concern
      include ::RSpec::Rails::RequestExampleGroup
      include ActiveSupport::Testing::TimeHelpers
      include TestHelper
      include Matchers

      included do
        before do
          rails_jsdom_clock
          rails_jsdom_take_over_pubsub
        end

        after do
          RailsJsdom.bridge.reset
          rails_jsdom_close_cables
          rails_jsdom_restore_pubsub
        end
      end

      # With a matcher, RSpec's `all` matcher. With anything else,
      # TestHelper#all.
      def all(*arguments, **filters)
        arguments.first.respond_to?(:matches?) ? ::RSpec::Matchers::BuiltIn::All.new(*arguments) : super
      end
    end
  end
end
