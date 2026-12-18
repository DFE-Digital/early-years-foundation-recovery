# Deployment and Content Maintenance and Recovery

## Disaster recovery

Restore the training site quickly with as little data loss as possible. There are two parts: restore the database, then restore the web application.

### What is backed up

| Component | Protection |
| --- | --- |
| Database (`s187p01-eyrecovery-psqlfs`) | Azure automated backups, 7 days, point-in-time restore, geo-redundant. High availability is **same-zone** only: it covers server failure, not a zone or region outage. |
| Web app (`eyrecovery-prod`) | Azure App Service automatic backups, hourly (shown on the app's **Backups** page). The **green** slot normally holds the previous release, so swapping back is the fastest rollback for a bad release. It shares the App Service Plan and region, so it does not cover loss of either. |
| Worker and releases | The worker has no backup. Both run from versioned images in GHCR and can be redeployed. |
| Infrastructure | Terraform in `terraform-azure/`. |
| Content | Contentful. Only one manual restore point exists (see below). |

### 1. Restore the database

If the server fails, the standby takes over automatically. Otherwise restore manually:

1. In the Azure portal open the Production Postgres Flexible Server **s187p01-eyrecovery-psqlfs**.
2. Select **Backup and restore**, choose the restore point (usually the latest) and run **Fast restore**. A restore creates a **new server**. Note its name.
3. For a regional outage choose **Geo-redundant restore** into another region. The database is private (delegated subnet, private DNS zone, no public access), so a virtual network, a delegated subnet and a private DNS zone must exist in that region first.
4. Check the restored server is reachable from the application subnet.

### 2. Point the applications at the restored database

A PIM request is needed for elevated privileges.

The web app (`eyrecovery-prod`), the **green** slot and the background worker (`eyrecovery-worker`) each have their own `DATABASE_URL`. The web app and worker use the production database. The green slot uses the separate `-psqldb-slot` database on the same server.

1. Update `DATABASE_URL` for the web app, the green slot and the worker to use the restored server name.
2. Update the GitHub secrets `WEBAPP_DATABASE_URL` and `WEBAPP_SLOT_DATABASE_URL` too. Terraform sets these values, so a later `terraform apply` would otherwise revert the change.
3. Restart the web app and worker.

### 3. Restore the web application

A PIM request is needed for elevated privileges.

For a bad release, swap the **green** slot back into production. Check it is the release you expect and that its `DATABASE_URL` is correct first.

To restore the web app from backup:

1. In App Service open **eyrecovery-prod** and select **Backups**. Hourly backups are listed.
2. Choose the last known good backup and select **Restore**.
3. Restore into the **green** slot with **Restore site configuration** ticked.
4. Under **Deployment slots**, swap green into production.
5. Check `DATABASE_URL` (see step 2).

If the web app or worker is missing, or the backups are lost with the App Service Plan, redeploy the last known good release instead:

1. Run the production deploy workflow (`azure-deploy-prod.yml`) for that release.
2. If the infrastructure is lost, run the Terraform deploy workflow (`tf-azure-deploy.yml`) first. In a new region or subscription this also needs the remote state, the OIDC service principal, the GitHub environment secrets, the Key Vault certificate and the DNS and public IP change.

### Not covered here

Redis (a cache, rebuilt by Terraform), Contentful restoration, and DNS and certificate ownership. The full rebuild into a clean zone has not yet been tested.

## Releases and content

Rolling back a failed code release and restoring a database has been tested and there
is a strategy in place to provide the same assurances with content.

However there are a number of improvements that could still be made:


### Recommendations

1. Ensure content restoration is possible whenever a coordinated code/content release is actioned.

   - Contentful does not provide the functionality, `Launch` to can only be used to publish.
   - If multiple entries need to be reverted or unpublished then a pre-launch clone
    of the environment must be made.
   - This places a restriction on teams of   content editors to pause work until the
    success of the combined code and content release can be verified.
   - There are a limited number of environments in the current plan so only one restore point of the  master can
   exist.

2. Synchronise the swap of web app and background worker and avoid deploying a worker when jobs are running.

   - The web server Azure AppService and background worker Azure Container share a
  database however migrations are only run within the AppService after a blue/green swap.
   - The worker will be recreated with new code before the web server can run any migrations it may require.
   - The deployment may interrupt active mail or data export jobs.

3. Mail jobs now have the capacity use MailEvents from Notify callbacks to remove
    users from the recipient scope ensuring that no duplicate messages are sent if the job is interrupted.

   - This is only implemented on the new module message but should be applied to all.
   - Mail messages can also be rescheduled outside of working hours.

4. Concurrent jobs are guarded against. `v0.15.4` increases the export schedule from daily to every two days
  to ensure an active job has time to complete and prevent the the next day's export from auto-expiring.

5. Increase the database server fast restore points in Azure to more than once in 24hrs

    - Additional cost may be incurred


