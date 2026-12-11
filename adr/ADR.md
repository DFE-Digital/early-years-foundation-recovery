# Architectural Decision Record Log

This log lists the architectural decisions for EYFS Recovery

<!-- adrlog -->

* [ADR-0000](0000-template.md) - Template
* [ADR-0001](0001-web-framework.md) - Primary development language and framework
* [ADR-0002](0002-database.md) - Use PostgreSQL for primary data store
* [ADR-0003](0003-development-environments.md) - Development Environments
* [ADR-0004](0004-video-hosting-platform.md) - Use YouTube as Video Hosting solution
* [ADR-0005](0005-authentication.md) - Use Devise for authentication
* [ADR-0006](0006-content-storage-strategy.md) - Use YAML + Markdown for Content
* [ADR-0007](0007-secrets-management.md) - Use Bitwarden for secrets management
* [ADR-0008](0008-deployment-environments.md) - Production, Integration, Staging and Content Preview environments will be resourced
* [ADR-0009](0009-infrastructure-as-code.md) - Deployment pipeline, and Infrastructure as Code
* [ADR-0010](0010-ci-cd-strategy.md) - CI/CD strategy: GitHub Actions + Review App Deployments on Azure
* [ADR-0011](0011-contentful.md) - Use Contentful CMS for content storage
* [ADR-0012](0012-linting.md) - Use Gov.UK Rubocop for code linting
* [ADR-0013](0013-security-vulnerabilities.md) - Use Trivy to monitor Docker vulnerabilities
* [ADR-0014](0014-postcodes.md) - Use UK_Postcode for validation and normalisation
* [ADR-0015](0015-event-tracking.md) - Event Tracking
* [ADR-0016](0016-accessibility-standards.md) - Use Pa11y CI to ensure WCAG standards
* [ADR-0017](0017-sensitive-data-encryption.md) - Use Active Record Encryption to protect sensitive data
* [ADR-0018](0018-user-tracking.md) - Use Hotjar for tracking user journeys
* [ADR-0019](0019-background-jobs.md) - Use Que for processing background jobs
* [ADR-0020](0020-password-vulnerability.md) - Use Devise Security and Devise Pwned Passwords
* [ADR-0021](0021-external-authentication.md) - Use GOV.UK One Login
* [ADR-0022](0022-sentry-monitoring.md) - Monitoring with Sentry
* [ADR-0023](0023-clarity-metrics.md) - Use Clarity for tracking user journeys
* [ADR-0024](0024-static-code-analysis.md) - Static application security testing
* [ADR-0025](0025-application-insights.md) - Deploy Azure Application Insights
* [ADR-0025-1](0025-application-insights/0025-1-telemetry-collector-app-insights-dev.md) -  Introduce OpenTelemetry and Azure Application Insights using a Telemetry Collector Container
* [ADR-0025-2](0025-application-insights/0025-2-opentelemetry_deployment_sidecar.md) - Embedded OpenTelemetry Collector
* [ADR-0026](0026-cookie-same-site-policy.md) - Cookie `SameSite` policy
* [ADR-0027](0027-start-training-reminder-timing.md) - Reduce Start Training Reminder Delay To One Week
* [ADR-0028](0028-bot-authentication.md) - Bot authentication improvements
* [ADR-0028](0028-content-security-policy-hardening.md) - Harden Content Security Policy and Introduce Controlled Rollout Mode
* [ADR-0029](0029-asset-pipeline-static-paths.md) - Serve govuk-frontend assets statically and disable runtime asset compilation
* [ADR-0030](0030-continue-module-reminder-timing.md) - Reduce Continue Module Reminder Delay To One Week
* [ADR-0031](0031-azure-managed-redis-cache.md) - Use Azure Managed Redis For Distributed Application Caching
* [ADR-0032](0032-ey-recovery-jump-box-vm-sizes.md) - Move EY Recovery Jump Boxes to v5 VM Sizes
* [ADR-0033](0033-redirect-incomplete-assessments.md) - Redirect Incomplete Assessments To The First Unanswered Question
* [ADR-0034](0034-basic-auth-in-non-prod-environments.md) - Add authentication to non-production environments

<!-- adrlogstop -->

For new ADRs, please use [0000-template.md](0000-template.md) as basis.

Run `./bin/docker-adr` after adding or updating records to update this TOC using [adr-log](https://adr.github.io/adr-log/)

More information on MADR is available at <https://adr.github.io/madr/>.

General information about architectural decision records is available at <https://adr.github.io/>.
