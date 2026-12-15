require "test_helper"

module RailsJsdom
  class StopReporterTest < ActiveSupport::TestCase
    SCRIPT = File.expand_path("../dummy/test/waits_for_children_at_exit.rb", __dir__)

    test "Minitest's run ends with Node stopped" do
      RailsJsdom.expects(:stop)

      StopReporter.new.report
    end

    test "Minitest adds the reporter to each run" do
      Minitest.stubs(:reporter).returns(reporters = [])
      Minitest.plugin_rails_jsdom_init({})

      assert_equal [ StopReporter ], reporters.map(&:class)
    end

    test "a parallel worker stops Node when its tests are done" do
      RailsJsdom.expects(:stop).at_least_once

      ActiveSupport::Testing::Parallelization.run_cleanup_hooks.each { |hook| hook.call(0) }
    end

    test "a test process that waits for its children at exit ends" do
      assert_predicate exit_status(workers: 1), :success?
    end

    test "parallel workers that wait for their children at exit end" do
      assert_predicate exit_status(workers: 2), :success?
    end

    private

    def exit_status(workers:)
      pid = Process.spawn({ "WORKERS" => workers.to_s }, RbConfig.ruby, "-Ilib", SCRIPT, out: File::NULL, err: File::NULL, pgroup: true)
      Timeout.timeout(60) { Process.wait2(pid).last }
    rescue Timeout::Error
      Process.kill("KILL", -pid)
      Process.wait2(pid).last
    end
  end
end
