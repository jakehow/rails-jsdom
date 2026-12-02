released_rails = !Gem.loaded_specs.fetch("actioncable").version.prerelease?
if released_rails
  require "simplecov"
  SimpleCov.start do
    skip "/test/"
    enable_coverage :branch
    minimum_coverage line: 100, branch: 100
  end
end

ENV["RAILS_ENV"] = "test"
require_relative "dummy/config/environment"
require "rails/test_help"
require "mocha/minitest"
require "rails_jsdom"

RailsJsdom.hidden_selectors = [ ".is-hidden" ]
RailsJsdom.page_setup = "test/rails_jsdom.page_setup.mjs"
