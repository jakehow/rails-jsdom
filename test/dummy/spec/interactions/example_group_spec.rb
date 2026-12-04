RSpec.describe "an interaction spec" do
  it "drives a page with the system test methods" do
    visit "/forms"
    fill_in "Nickname", with: "Bee"

    expect(find_field("Nickname").value).to eq("Bee")
  end

  it "starts each example without a page" do
    expect { current_path }.to raise_error(RailsJsdom::Error, /visit a page/)
  end

  it "is a request spec" do
    get "/second"

    expect(response).to have_http_status(:ok)
  end
end
