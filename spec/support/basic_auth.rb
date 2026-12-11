RSpec.shared_context "when basic auth is enabled" do
  before do
    config = Rails.application.config
    allow(config).to receive(:respond_to?).and_call_original
    allow(config).to receive(:respond_to?).with(:basic_auth_username).and_return(true)
    allow(config).to receive(:respond_to?).with(:basic_auth_password).and_return(true)

    without_partial_double_verification do
      allow(config).to receive_messages(basic_auth_username: "username", basic_auth_password: "password")
    end
  end
end
