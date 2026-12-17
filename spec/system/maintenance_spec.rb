require "rails_helper"

RSpec.describe "Service unavailable" do
  shared_examples "down for maintenance" do
    it "makes the service unavailable" do
      expect(page).to have_title "Early years child development training : Sorry, the service is unavailable"
      expect(page).to have_text "Sorry, the service is unavailable"
    end
  end

  before do
    allow(Rails.application).to receive(:maintenance?).and_return(true)
    visit destination
  end

  context "with internal health check" do
    let(:destination) { "/health" }

    specify do
      get destination
      expect(response).to be_successful
    end
  end

  context "with maintenance page" do
    let(:destination) { "/maintenance" }

    specify do
      get destination
      expect(response).to be_successful
    end
  end

  context "with a public page" do
    let(:destination) { "/" }

    specify do
      get destination
      expect(response).not_to be_successful
    end

    it_behaves_like "down for maintenance"
  end

  context "with a private page" do
    let(:destination) { "/my-account" }

    specify do
      get destination
      expect(response).not_to be_successful
    end

    it_behaves_like "down for maintenance"
  end
end
