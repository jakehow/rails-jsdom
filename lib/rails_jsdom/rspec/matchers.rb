module RailsJsdom
  module RSpec
    # RSpec matchers for the page, for an element, and for anything else with
    # the RailsJsdom::TestHelper assertions. They are included in every
    # interaction spec.
    #
    #   expect(page).to have_text("Saved")
    #   expect(page).to have_css(".cart-item", count: 2)
    #   expect(page).to have_no_link("Delete")
    #   expect(find("#cart")).not_to have_text("Mug")
    #
    # Each matcher takes the arguments and filters of the assertion it is
    # named after: `have_css` those of TestHelper#assert_selector, `have_link`
    # those of TestHelper#assert_link, and so on. A `have_no_` matcher and
    # `not_to` both check that nothing matches. The page is settled before a
    # matcher reads it, so matchers never wait.
    module Matchers
      ASSERTIONS = {
        text: %i[assert_text assert_no_text],
        content: %i[assert_text assert_no_text],
        selector: %i[assert_selector assert_no_selector],
        css: %i[assert_selector assert_no_selector],
        field: %i[assert_field assert_no_field],
        button: %i[assert_button assert_no_button],
        link: %i[assert_link assert_no_link],
        current_path: %i[assert_current_path assert_no_current_path],
        title: %i[assert_title assert_no_title],
        select: %i[rails_jsdom_assert_select rails_jsdom_assert_no_select]
      }.freeze # :nodoc:

      ASSERTIONS.each do |name, (assertion, refutation)|
        define_method(:"have_#{name}") do |*arguments, **options|
          Matcher.new(:"have_#{name}", assertion, refutation, arguments, options)
        end

        define_method(:"have_no_#{name}") do |*arguments, **options|
          Matcher.new(:"have_no_#{name}", refutation, assertion, arguments, options)
        end
      end

      # Passes when a checked checkbox or radio button is found by `locator`.
      def have_checked_field(locator = nil, **filters)
        have_field(locator, checked: true, **filters)
      end

      # Passes when an unchecked checkbox or radio button is found by
      # `locator`.
      def have_unchecked_field(locator = nil, **filters)
        have_field(locator, unchecked: true, **filters)
      end
    end
  end
end
