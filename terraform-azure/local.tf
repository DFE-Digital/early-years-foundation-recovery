locals {
  otel_environment_name = {
    development = "Dev"
    staging     = "Staging"
    production  = "Production"
  }[var.environment]
  otel_resource_attributes = "deployment.environment.name=${local.otel_environment_name}"

  # Common tags to be assigned to resources
  common_tags = {
    "Environment"      = var.environment
    "Parent Business"  = "Children’s Care"
    "Portfolio"        = "Newly Onboarded"
    "Product"          = "EY Recovery"
    "Service"          = "Newly Onboarded"
    "Service Line"     = "Newly Onboarded"
    "Service Offering" = "EY Recovery"
  }

  # Web Application Configuration
  webapp_app_settings = merge({
    "ENVIRONMENT"                            = var.environment
    "DATABASE_URL"                           = var.webapp_database_url
    "WEBSITES_ENABLE_APP_SERVICE_STORAGE"    = "false"
    "BOT_TOKEN"                              = var.webapp_config_bot_token
    "USER_PASSWORD"                          = var.webapp_config_user_password
    "CONTENTFUL_ENVIRONMENT"                 = var.webapp_config_contentful_environment != "" ? var.webapp_config_contentful_environment : null
    "CONTENTFUL_PREVIEW"                     = var.webapp_config_contentful_preview != "" ? var.webapp_config_contentful_preview : null
    "DISABLE_PRE_CONFIDENCE_CHECK"           = var.webapp_config_disable_pre_confidence_check
    "DOMAIN"                                 = var.webapp_config_domain
    "EDITOR"                                 = var.webapp_config_editor
    "FEEDBACK_URL"                           = var.webapp_config_feedback_url
    "ACCESSIBILITY_URL"                      = var.webapp_config_accessibility_url
    "GOVUK_NOTIFY_API_KEY"                   = var.webapp_config_govuk_notify_api_key
    "GOOGLE_CLOUD_BUCKET"                    = var.webapp_config_google_cloud_bucket
    "GROVER_NO_SANDBOX"                      = var.webapp_config_grover_no_sandbox
    "MAINTENANCE"                            = var.environment == "development" ? "no" : "false"
    "SHOW_IMPORTANT_BANNER"                  = var.webapp_config_show_important_banner
    "NODE_ENV"                               = var.webapp_config_node_env
    "RAILS_ENV"                              = var.webapp_config_rails_env
    "RAILS_LOG_TO_STDOUT"                    = var.webapp_config_rails_log_to_stdout
    "RAILS_MASTER_KEY"                       = var.webapp_config_rails_master_key
    "RAILS_MAX_THREADS"                      = var.webapp_config_rails_max_threads
    "RAILS_SERVE_STATIC_FILES"               = var.webapp_config_rails_serve_static_files
    "SENTRY_DSN"                             = var.webapp_config_sentry_dsn
    "TRACKING_ID"                            = var.tracking_id
    "CLARITY_TRACKING_ID"                    = var.clarity_tracking_id
    "APPLICATION_INSIGHTS_CONNECTION_STRING" = module.monitor.insights_connection_string
    "SPLUNK_ACCESS_TOKEN"                    = var.splunk_access_token
    "SPLUNK_REALM"                           = var.splunk_realm
    "OTEL_SERVICE_NAME"                      = "early-years-foundation-recovery"
    "OTEL_RESOURCE_ATTRIBUTES"               = local.otel_resource_attributes
    "OTEL_EXPORTER_OTLP_ENDPOINT"            = "http://localhost:4318/v1/traces"
    "WEB_CONCURRENCY"                        = var.webapp_config_web_concurrency
    "WEBSITES_CONTAINER_START_TIME_LIMIT"    = 720
    "BASIC_AUTH_USERNAME"                    = var.webapp_config_basic_auth_username
    "BASIC_AUTH_PASSWORD"                    = var.webapp_config_basic_auth_password
  }, local.redis_app_settings)

  webapp_slot_app_settings = merge({
    "ENVIRONMENT"                            = var.environment
    "DATABASE_URL"                           = var.webapp_slot_database_url
    "WEBSITES_ENABLE_APP_SERVICE_STORAGE"    = "false"
    "BOT_TOKEN"                              = var.webapp_config_bot_token
    "USER_PASSWORD"                          = var.webapp_config_user_password
    "CONTENTFUL_ENVIRONMENT"                 = var.webapp_config_contentful_environment != "" ? var.webapp_config_contentful_environment : null
    "CONTENTFUL_PREVIEW"                     = var.webapp_config_contentful_preview != "" ? var.webapp_config_contentful_preview : null
    "DISABLE_PRE_CONFIDENCE_CHECK"           = var.webapp_config_disable_pre_confidence_check
    "DOMAIN"                                 = var.webapp_config_domain
    "EDITOR"                                 = var.webapp_config_editor
    "FEEDBACK_URL"                           = var.webapp_config_feedback_url
    "ACCESSIBILITY_URL"                      = var.webapp_config_accessibility_url
    "GOVUK_NOTIFY_API_KEY"                   = var.webapp_config_govuk_notify_api_key
    "GOOGLE_CLOUD_BUCKET"                    = var.webapp_config_google_cloud_bucket
    "GROVER_NO_SANDBOX"                      = var.webapp_config_grover_no_sandbox
    "MAINTENANCE"                            = var.environment == "development" ? "no" : "false"
    "SHOW_IMPORTANT_BANNER"                  = var.webapp_config_show_important_banner
    "NODE_ENV"                               = var.webapp_config_node_env
    "RAILS_ENV"                              = var.webapp_config_rails_env
    "RAILS_LOG_TO_STDOUT"                    = var.webapp_config_rails_log_to_stdout
    "RAILS_MASTER_KEY"                       = var.webapp_config_rails_master_key
    "RAILS_MAX_THREADS"                      = var.webapp_config_rails_max_threads
    "RAILS_SERVE_STATIC_FILES"               = var.webapp_config_rails_serve_static_files
    "TRACKING_ID"                            = var.tracking_id
    "CLARITY_TRACKING_ID"                    = var.clarity_tracking_id
    "APPLICATION_INSIGHTS_CONNECTION_STRING" = module.monitor.insights_connection_string
    "SPLUNK_ACCESS_TOKEN"                    = var.splunk_access_token
    "SPLUNK_REALM"                           = var.splunk_realm
    "OTEL_SERVICE_NAME"                      = "early-years-foundation-recovery"
    "OTEL_RESOURCE_ATTRIBUTES"               = local.otel_resource_attributes
    "OTEL_EXPORTER_OTLP_ENDPOINT"            = "http://localhost:4318/v1/traces"
    "WEB_CONCURRENCY"                        = var.webapp_config_web_concurrency
    "WEBSITES_CONTAINER_START_TIME_LIMIT"    = 720
    }, local.redis_app_settings, local.redis_enabled ? {
    CACHE_NAMESPACE = "${var.resource_name_prefix}:green"
  } : {})

  # Background Worker Application Configuration, passed securely to container instances
  app_worker_environment_variables = {
    "DATABASE_URL"                = var.webapp_database_url
    "GCS_CREDENTIALS"             = var.gcs_credentials
    "GOVUK_NOTIFY_API_KEY"        = var.webapp_config_govuk_notify_api_key
    "GOOGLE_CLOUD_BUCKET"         = var.webapp_config_google_cloud_bucket
    "RAILS_ENV"                   = var.webapp_config_rails_env
    "RAILS_LOG_TO_STDOUT"         = var.webapp_config_rails_log_to_stdout
    "RAILS_MASTER_KEY"            = var.webapp_config_rails_master_key
    "SPLUNK_ACCESS_TOKEN"         = var.splunk_access_token
    "SPLUNK_REALM"                = var.splunk_realm
    "OTEL_SERVICE_NAME"           = "early-years-foundation-recovery"
    "OTEL_RESOURCE_ATTRIBUTES"    = local.otel_resource_attributes
    "OTEL_EXPORTER_OTLP_ENDPOINT" = "http://localhost:4318/v1/traces"
  }

  # Review Application Configuration
  reviewapp_app_settings = {
    "ENVIRONMENT"                            = var.environment
    "DATABASE_URL"                           = var.webapp_database_url
    "WEBSITES_ENABLE_APP_SERVICE_STORAGE"    = "false"
    "BOT_TOKEN"                              = var.webapp_config_bot_token
    "USER_PASSWORD"                          = var.webapp_config_user_password
    "CONTENTFUL_ENVIRONMENT"                 = var.reviewapp_config_contentful_environment != "" ? var.reviewapp_config_contentful_environment : null
    "CONTENTFUL_PREVIEW"                     = var.reviewapp_config_contentful_preview != "" ? var.reviewapp_config_contentful_preview : null
    "DISABLE_PRE_CONFIDENCE_CHECK"           = var.reviewapp_config_disable_pre_confidence_check
    "DASHBOARD_UPDATE"                       = false
    "DOMAIN"                                 = var.webapp_config_domain
    "EDITOR"                                 = var.webapp_config_editor
    "FEEDBACK_URL"                           = var.webapp_config_feedback_url
    "ACCESSIBILITY_URL"                      = var.webapp_config_accessibility_url
    "GOVUK_NOTIFY_API_KEY"                   = var.webapp_config_govuk_notify_api_key
    "GOOGLE_CLOUD_BUCKET"                    = var.webapp_config_google_cloud_bucket
    "GROVER_NO_SANDBOX"                      = var.webapp_config_grover_no_sandbox
    "SHOW_IMPORTANT_BANNER"                  = var.reviewapp_config_show_important_banner
    "NODE_ENV"                               = var.webapp_config_node_env
    "RAILS_ENV"                              = var.webapp_config_rails_env
    "RAILS_LOG_TO_STDOUT"                    = var.webapp_config_rails_log_to_stdout
    "RAILS_MASTER_KEY"                       = var.webapp_config_rails_master_key
    "RAILS_MAX_THREADS"                      = var.webapp_config_rails_max_threads
    "RAILS_SERVE_STATIC_FILES"               = var.webapp_config_rails_serve_static_files
    "APPLICATION_INSIGHTS_CONNECTION_STRING" = module.monitor.insights_connection_string
    "SPLUNK_ACCESS_TOKEN"                    = var.splunk_access_token
    "SPLUNK_REALM"                           = var.splunk_realm
    "OTEL_SERVICE_NAME"                      = "early-years-foundation-recovery"
    "OTEL_RESOURCE_ATTRIBUTES"               = local.otel_resource_attributes
    "OTEL_EXPORTER_OTLP_ENDPOINT"            = "http://localhost:4318/v1/traces"
    "WEB_CONCURRENCY"                        = var.webapp_config_web_concurrency
    "WEBSITES_CONTAINER_START_TIME_LIMIT"    = 720
    "BASIC_AUTH_USERNAME"                    = var.webapp_config_basic_auth_username
    "BASIC_AUTH_PASSWORD"                    = var.webapp_config_basic_auth_password
  }
}
