ENV["RAILS_ENV"] = "test"
require_relative "../config/environment"
require "rails/test_help"
require "rails_jsdom"

class WaitsForChildrenAtExit < RailsJsdom::TestCase
  parallelize(workers: ENV.fetch("WORKERS").to_i, threshold: 0)

  2.times do |number|
    test "a page opens before the process waits for its children, #{number}" do
      visit "/"
      at_exit { wait_for_child }

      assert_current_path "/"
    end
  end

  private

  def wait_for_child
    Process.waitpid
  rescue Errno::ECHILD
    nil
  end
end
