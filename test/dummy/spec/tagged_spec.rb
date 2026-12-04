RSpec.describe "a spec outside spec/interactions", type: :interaction do
  it "is an interaction spec when its type says so" do
    visit "/second"

    expect(page).to have_current_path("/second")
  end
end
