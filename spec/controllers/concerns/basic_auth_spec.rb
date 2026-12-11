require "rails_helper"

# rubocop:disable Rails/ApplicationController
class TestController < ActionController::Base
  include BasicAuth

  def index
    render plain: "ok"
  end
end
# rubocop:enable Rails/ApplicationController

RSpec.describe "Basic Auth", type: :controller do
  controller(TestController) {}

  context "when basic auth is not enabled" do
    it "accepts the request" do
      get :index

      expect(response).to have_http_status(:success)
    end
  end

  context "when basic auth is enabled" do
    before do
      config = Rails.application.config
      allow(config).to receive(:respond_to?).and_call_original
      allow(config).to receive(:respond_to?).with(:basic_auth_username).and_return(true)
      allow(config).to receive(:respond_to?).with(:basic_auth_password).and_return(true)

      without_partial_double_verification do
        allow(config).to receive_messages(basic_auth_username: "username", basic_auth_password: "password")
      end
    end

    context "when authorization header is present" do
      before do
        request.headers["Authorization"] = ActionController::HttpAuthentication::Basic.encode_credentials(provided_username, provided_password)
      end

      context "with valid credentials" do
        let(:provided_username) { "username" }
        let(:provided_password) { "password" }

        it "accepts the request" do
          get :index

          expect(response).to have_http_status(:success)
        end
      end

      context "with an invalid username" do
        let(:provided_username) { "wrong-user" }
        let(:provided_password) { "password" }

        it "rejects the request" do
          get :index

          expect(response).to have_http_status(:unauthorized)
          expect(response.headers["WWW-Authenticate"]).to start_with("Basic")
        end
      end

      context "with an invalid password" do
        let(:provided_username) { "username" }
        let(:provided_password) { "wrong-password" }

        it "rejects the request" do
          get :index

          expect(response).to have_http_status(:unauthorized)
          expect(response.headers["WWW-Authenticate"]).to start_with("Basic")
        end
      end
    end

    context "when authorization header is not present" do
      it "rejects the request" do
        get :index

        expect(response).to have_http_status(:unauthorized)
        expect(response.headers["WWW-Authenticate"]).to start_with("Basic")
      end
    end
  end
end
