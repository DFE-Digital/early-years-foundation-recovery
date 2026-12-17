require "rails_helper"

RSpec.describe "Homes", type: :request do
  specify do
    get "/"
    expect(response).to be_successful
  end

  specify do
    get "/health"
    expect(response).to be_successful
  end

  it "shows the number of live modules" do
    get root_path

    expected_summary = I18n.t(
      "home.modules_summary",
      count: Training::Module.live.count,
    )
    expect(response.body).to include(expected_summary)
  end

  context "when basic auth is enabled" do
    include_context "when basic auth is enabled"

    specify do
      get "/"
      expect(response).not_to be_successful
    end

    specify do
      get "/health"
      expect(response).to be_successful
    end
  end
end
