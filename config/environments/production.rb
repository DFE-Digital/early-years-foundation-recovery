require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Code is not reloaded between requests.
  config.cache_classes = true

  # Eager load code on boot. This eager loads most of Rails and
  # your application in memory, allowing both threaded web servers
  # and those relying on copy on write to perform better.
  # Rake tasks automatically ignore this option for performance.
  config.eager_load = true

  # Full error reports are disabled and caching is turned on.
  config.consider_all_requests_local       = false
  config.action_controller.perform_caching = true

  # Ensures that a master key has been made available in either ENV["RAILS_MASTER_KEY"]
  # or in config/master.key. This key is used to decrypt credentials (and other encrypted files).
  config.require_master_key = ENV["SECRET_KEY_BASE"].blank?

  # Disable serving static files from the `/public` folder by default since
  # Apache or NGINX already handles this.
  config.public_file_server.enabled = ENV["RAILS_SERVE_STATIC_FILES"].present?

  # Do not fallback to assets pipeline if a precompiled asset is missed.
  config.assets.compile = false

  # Enable serving of images, stylesheets, and JavaScripts from an asset server.
  # config.asset_host = "http://assets.example.com"

  # Specifies the header that your server uses for sending files.
  # config.action_dispatch.x_sendfile_header = "X-Sendfile" # for Apache
  # config.action_dispatch.x_sendfile_header = "X-Accel-Redirect" # for NGINX

  if Rails.application.preview?
    # Contentful Live-Preview of secured pages, we need to set the cookies to none to allow the preview to work
    # this cannot be set to strict as it will break gov one login
    config.action_dispatch.cookies_same_site_protection = :none
    # elsif Rails.application.live?
    #   config.action_dispatch.cookies_same_site_protection = :strict
    # else
    #   config.action_dispatch.cookies_same_site_protection = :lax
  end

  # Use integration GOV.UK One Login environment for development and staging.
  if %w[development staging].include?(ENV["ENVIRONMENT"])
    config.gov_one_base_uri = credentials.dig(:gov_one, :integration, :base_uri)
    config.gov_one_private_key = credentials.dig(:gov_one, :integration, :private_key)
    config.gov_one_client_id = credentials.dig(:gov_one, :integration, :client_id)
  end

  # Add basic auth in dev, staging and review apps
  if %w[development staging review].include?(ENV["ENVIRONMENT"])
    config.basic_auth_username = ENV["BASIC_AUTH_USERNAME"]
    config.basic_auth_password = ENV["BASIC_AUTH_PASSWORD"]
  end

  # Store uploaded files on the local file system (see config/storage.yml for options).
  config.active_storage.service = :local

  # Mount Action Cable outside main process or domain.
  # config.action_cable.mount_path = nil
  # config.action_cable.url = "wss://example.com/cable"
  # config.action_cable.allowed_request_origins = [ "http://example.com", /http:\/\/example.*/ ]

  # Force all access to the app over SSL, use Strict-Transport-Security, and use secure cookies.
  config.force_ssl = true

  # Include generic and useful information about system operation, but avoid logging too much
  # information to avoid inadvertent exposure of personally identifiable information (PII).
  config.log_level = :info

  # Prepend all log lines with the following tags.
  config.log_tags = [:request_id]

  if ENV["REDIS_URL"].present?
    config.cache_store = [
      :redis_cache_store,
      {
        url: ENV.fetch("REDIS_URL"),
        namespace: ENV.fetch("CACHE_NAMESPACE", "early-years-foundation-recovery"),
        expires_in: 1.hour,
        connect_timeout: 1,
        read_timeout: 1,
        write_timeout: 1,
        reconnect_attempts: 1,
      },
    ]
  end

  # Use a real queuing backend for Active Job (and separate queues per environment).
  # config.active_job.queue_adapter     = :resque
  # config.active_job.queue_name_prefix = "early_years_foundation_recovery_production"

  config.action_mailer.perform_caching = false
  config.action_mailer.perform_deliveries = false if config.review_app

  # Ignore bad email addresses and do not raise email delivery errors.
  # Set this to true and configure the email server for immediate delivery to raise delivery errors.
  # config.action_mailer.raise_delivery_errors = false

  # Configure default url for email
  # Needs to be set as the URL for the production app.
  config.action_mailer.default_url_options = { host: ENV["DOMAIN"] }

  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation cannot be found).
  config.i18n.fallbacks = true

  # Don't log any deprecations.
  config.active_support.report_deprecations = false

  # Use default logging formatter so that PID and timestamp are not suppressed.
  config.log_formatter = ::Logger::Formatter.new

  # Use a different logger for distributed setups.
  # require "syslog/logger"
  # config.logger = ActiveSupport::TaggedLogging.new(Syslog::Logger.new "app-name")

  if ENV["RAILS_LOG_TO_STDOUT"].present?
    require Rails.root.join("lib/opentelemetry_configuration")

    stdout_logger           = ActiveSupport::Logger.new($stdout)
    stdout_logger.formatter = config.log_formatter
    stdout_logger           = ActiveSupport::TaggedLogging.new(stdout_logger)

    if OpenTelemetryConfiguration.logs_enabled?
      require Rails.root.join("lib/telemetry_logger")
      telemetry_logger = ActiveSupport::TaggedLogging.new(TelemetryLogger.new)
      config.logger = ActiveSupport::BroadcastLogger.new(stdout_logger, telemetry_logger)
    else
      config.logger = stdout_logger
    end
  end

  # Do not dump schema after migrations.
  config.active_record.dump_schema_after_migration = false
end
