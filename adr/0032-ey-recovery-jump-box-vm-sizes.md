# Move EY Recovery Jump Boxes to v5 VM Sizes

* Status: accepted

## Context and Problem Statement

Azure is increasing prices for V2-series VM sizes from 1 February 2027. The
EY Recovery production, test and development jump boxes currently use
`Standard_DS1_v2`:

* `s187p01-eyrecovery-psqlfs-vm` (production)
* `s187t01-eyrecovery-psqlfs-vm` (test/staging)
* `s187d01-eyrecovery-psqlfs-vm` (development)

The VMs must move to a non-V2 size before the price increase. The production
and test target is `Standard_D2s_v5`. Using the same size in development avoids
introducing a smaller, unvalidated configuration for a jump box.

## Decision Drivers

* Avoid the V2-series price increase.
* Keep production and test on the requested `Standard_D2s_v5` size.
* Keep the three jump boxes on a consistent, supportable configuration.
* Verify regional SKU eligibility in each subscription before resizing.

## Considered Options

1. Keep `Standard_DS1_v2`.
2. Move all three VMs to `Standard_D2s_v5`.
3. Use a smaller, workload-specific size in development.

## Decision Outcome

Chosen option: 2.

Resize all three VMs to `Standard_D2s_v5`. The size is listed without
subscription or regional restrictions in all three EY Recovery subscriptions.
SKU eligibility does not guarantee available capacity at the time of resizing.

The VMs are not managed by this repository's Terraform configuration, so
perform the resize using the approved Azure operational process rather than
adding them to the application infrastructure state.

## Consequences

* Resizing requires a VM restart and temporarily interrupts jump-box access.
  Schedule and coordinate each resize with the operators who depend on it.
* After each resize, confirm the VM is running at the target size and have an
  administrator verify access before considering the change complete.
* Using `Standard_D2s_v5` in development may cost more than a smaller
  workload-appropriate SKU; revisit only after measuring development usage.
* If the target size cannot be allocated in a subscription, pause that VM's
  resize and select an eligible v5 alternative before proceeding.
