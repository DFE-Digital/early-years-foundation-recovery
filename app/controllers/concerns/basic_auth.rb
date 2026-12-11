module BasicAuth
  extend ActiveSupport::Concern

  included do
    before_action :add_basic_auth, if: :basic_authentication_enabled?
  end

  # @return [Boolean]
  def basic_authentication_enabled?
    Rails.application.config.respond_to?(:basic_auth_username) &&
      Rails.application.config.respond_to?(:basic_auth_password)
  end

  # @return [void]
  def add_basic_auth
    authenticate_or_request_with_http_basic do |username, password|
      username == Rails.application.config.basic_auth_username &&
        password == Rails.application.config.basic_auth_password
    end
  end
end
