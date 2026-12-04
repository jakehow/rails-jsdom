RSpec.describe "a spec in spec/interactions with its own type", type: :request do
  it "keeps that type" do
    expect(self).not_to respond_to(:visit)
  end
end
