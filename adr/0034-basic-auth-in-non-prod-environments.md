# Add authentication to non-production environments

* Status: accepted

## Context and Problem Statement

Currently, we have a development and staging instance of the application, hosted on the
public Internet which, anyone can potentially access. This is uses the integration instance
of GOV.UK One Login, and can also contain content and features that are not ready for 
public consumption.

At the moment, there is a risk that members of the public can access this environment, and
potentially see misleading or incorrect information, without being aware they are not on the
live site.

## Decision Drivers

- Prevent unauthorised users from accessing staging or dev
- Allow users who are authorised to access staging or dev with the minimum of fuss
- Add light-touch authentication, which is easy for developers to add/maintain

## Considered Options

The easiest option here is to add basic authentication to dev or staging - this will 
prevent users who do not have access to the staging/dev instances from accessing either
instance, while making it easy for team members and interested parties to access the instances.

We could also add a more sophisticated login system using Devise or similar, but this would
require managing another set of users alongside the GOV.UK One Login users, and only managing
this in non-production environments.

Another thing we could consider is only allowing access to non-production instances to users 
who are accessing the site via a known DfE IP address, but this is potentially more complex, 
and risks partner organisations etc not being able to access the sites if they need to.

## Decision Outcome

We will add basic authentication to non-production sites. The usernames and passwords will be
stored as GitHub secrets and passed to the application as environment variables via the Terraform
variables. This will ensure a single source of truth for the usernames and passwords, and will 
allow us to change them easily if we need to, and use them in smoke tests and E2E tests easily.

This change will need to be communicated prior to deploy, and the usernames/passwords documented
in a well-known place, such as Confluence.

In the future, we may want to look at skipping basic auth for users accessing the site via
DfE IP addresss/network, but we will deploy this change first, as the simplest first step.

