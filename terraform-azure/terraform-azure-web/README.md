# Azure Web Module

This module provisions a new Azure App Service to host a Docker container for a Web Application.

## Microsoft Defender for App Service

The module enables Microsoft Defender for App Service (`AppServices`, `Standard` tier)
on the subscription when `environment` is not `development`. This is the only paid
tier for this plan, matching the `standard` SKU used for Key Vault. The plan is
subscription-wide and billed per App Service instance, so review the cost before
applying to a subscription that hosts other App Services.