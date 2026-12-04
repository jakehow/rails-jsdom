RSpec.describe "matchers" do
  before { visit "/forms" }

  def failure_of(&expectation)
    expectation.call
  rescue RSpec::Expectations::ExpectationNotMetError => failure
    failure.message
  end

  it "matches the page text" do
    expect(page).to have_text("Prices")
    expect(page).to have_content(/Pri.es/)
    expect(page).to have_no_text("Hidden note")
    expect(page).not_to have_content("Hidden note")
  end

  it "matches elements by CSS selector and filters" do
    expect(page).to have_css("#cart li", count: 2)
    expect(page).to have_selector("#cart li", text: "Mug")
    expect(page).to have_no_css("#cart li", text: "Cup")
    expect(page).not_to have_selector("#missing")
  end

  it "matches fields" do
    expect(page).to have_field("Nickname", with: "Ace")
    expect(page).to have_no_field("Nickname", with: "Bee")
    expect(page).to have_checked_field("Newsletter")
    expect(page).to have_unchecked_field("Remember me")
  end

  it "matches selects" do
    expect(page).to have_select("Country", selected: "Mexico")
    expect(page).to have_no_select("Country", selected: "Canada")
    expect(page).not_to have_select("Nickname")
  end

  it "matches buttons and links" do
    expect(page).to have_button("Save preferences")
    expect(page).to have_no_button("Archive")
    expect(page).to have_link("Second page", href: "/second")
    expect(page).to have_no_link("Second page", href: "/third")
  end

  it "matches the current path and the title" do
    expect(page).to have_current_path("/forms")
    expect(page).to have_no_current_path("/echo")
    expect(page).to have_title("Forms", exact: true)
    expect(page).to have_no_title("Echo")
  end

  it "matches inside an element" do
    expect(find("#cart")).to have_text("Mug")
    expect(find("#cart")).not_to have_css("h1")
  end

  it "fails with the message of the assertion" do
    expect(failure_of { expect(page).to have_css("#cart li", count: 3) }).to eq('Expected 3..3 elements matching css "#cart li", found 2')
    expect(failure_of { expect(page).to have_select("Country", selected: "Canada") }).to eq('Expected a select matching "Country", selected: "Canada"')
  end

  it "fails a negated expectation with the message of the opposite assertion" do
    expect(failure_of { expect(page).not_to have_text("Prices") }).to eq('Expected the page text not to include "Prices"')
    expect(failure_of { expect(page).to have_no_select("Country") }).to eq('Expected no select matching "Country"')
    expect(failure_of { expect(page).not_to have_no_text("Hidden note") }).to eq('Expected the page text to include "Hidden note"')
  end

  it "describes a matcher by its name, arguments and filters" do
    expect(have_css("#cart li", count: 2).description).to eq('have css "#cart li" count: 2')
  end

  it "joins matchers with and, and with or" do
    expect(page).to have_css("#cart li", count: 2).and have_no_css("#missing")
    expect(page).to have_text("No such text").or have_text("Prices")
  end

  it "keeps RSpec's all matcher beside the all finder" do
    expect(all("#cart li").map(&:text)).to all(include("Remove"))
  end
end
