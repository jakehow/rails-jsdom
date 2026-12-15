require "rspec/rails"
require "rails_jsdom"

module RailsJsdom
  # RSpec support. Require `rails_jsdom/rspec` in `spec/rails_helper.rb`, after
  # `rspec/rails`. Specs in `spec/interactions`, and specs with
  # `type: :interaction`, are then interaction specs: request specs with the
  # helpers of RailsJsdom::TestHelper and the matchers of
  # RailsJsdom::RSpec::Matchers.
  #
  #   RSpec.describe "project filter" do
  #     it "leaves one card visible" do
  #       visit projects_path
  #       fill_in "search", with: "Billing"
  #
  #       expect(page).to have_css("[data-project-filter-target=card]", count: 1)
  #     end
  #   end
  module RSpec
  end
end

require_relative "rspec/matcher"
require_relative "rspec/matchers"
require_relative "rspec/example_group"

RSpec.configure do |config|
  config.include RailsJsdom::RSpec::ExampleGroup, type: :interaction
  config.after(:suite) { RailsJsdom.stop }
  config.define_derived_metadata(file_path: %r{/spec/interactions/}) do |metadata|
    metadata[:type] ||= :interaction
  end
end
