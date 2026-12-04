require "test_helper"
require "rails_jsdom/rspec"

module RailsJsdom
  class RSpecTest < ActiveSupport::TestCase
    test "the dummy app's interaction specs pass" do
      output = StringIO.new
      status = ::RSpec::Core::Runner.run([ File.expand_path("../dummy/spec", __dir__) ], output, output)

      assert_equal 0, status, output.string
    end
  end
end
