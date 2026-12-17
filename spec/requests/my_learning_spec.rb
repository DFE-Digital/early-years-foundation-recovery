require "rails_helper"

RSpec.describe "My modules", type: :request do
  describe "GET /my-modules" do
    before do
      sign_in create(:user, :registered)
    end

    specify do
      get "/my-modules"
      expect(response).to be_successful
    end

    it "lists training modules" do
      get my_modules_path
      expect(response.body).to include("My modules")
    end
  end
end
