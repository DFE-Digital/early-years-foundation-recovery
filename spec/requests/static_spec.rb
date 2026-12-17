require "rails_helper"

RSpec.describe "Static page", :cms, type: :request do
  context "when accessibility statement has moved" do
    before { allow(Rails.configuration).to receive(:accessibility_url).and_return("https://accessibility-statements.education.gov.uk/statement/14") }

    specify do
      get "/accessibility-statement"
      expect(response).to have_http_status(:moved_permanently)
      expect(response).to redirect_to("https://accessibility-statements.education.gov.uk/statement/14")
    end

    context "when ACCESSIBILITY_URL is unset" do
      before { allow(Rails.configuration).to receive(:accessibility_url).and_return("") }

      specify do
        get "/accessibility-statement"
        expect(response).to have_http_status(:moved_permanently)
        expect(response).to redirect_to("/")
      end
    end
  end

  context "when public" do
    specify do
      get "/settings/cookie-policy"
      expect(response).to be_successful
    end

    specify do
      get "/new-registration"
      expect(response).to be_successful
    end

    specify do
      get "/other-problems-signing-in"
      expect(response).to be_successful
    end

    specify do
      get "/promotional-materials"
      expect(response).to be_successful
    end

    specify do
      get "/sitemap"
      expect(response).to be_successful
    end

    specify do
      get "/terms-and-conditions"
      expect(response).to be_successful
    end

    specify do
      get "/wifi-and-data"
      expect(response).to be_successful
    end

    specify "does not disclose server software" do
      get "/accessibility-statement"
      expect(response.headers.keys.map(&:downcase)).not_to include("server")
    end
  end

  context "when authentication is required" do
    specify do
      get "/whats-new"
      expect(response).to have_http_status(:redirect)
    end
  end

  context "with errors" do
    specify do
      get "/404"
      expect(response).to have_http_status(:not_found)
    end

    specify do
      get "/foo"
      expect(response).to have_http_status(:not_found)
    end

    specify do
      get "/500"
      expect(response).to have_http_status(:internal_server_error)
    end
  end
end
