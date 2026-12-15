module RailsJsdom
  class StopReporter < Minitest::AbstractReporter # :nodoc: all
    module Plugin
      def plugin_rails_jsdom_init(_options)
        reporter << StopReporter.new
      end
    end

    def report
      RailsJsdom.stop
    end
  end
end

Minitest.extend(RailsJsdom::StopReporter::Plugin)
Minitest.extensions << "rails_jsdom"
ActiveSupport::TestCase.parallelize_teardown { RailsJsdom.stop }
