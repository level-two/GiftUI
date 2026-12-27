---
id: FW-052
feature: external-application-integration
title: Configuration and Resource Advice
status: captured
authors:
  - codex
created: 2026-12-26
updated: 2026-12-26
source:
  - RFC-013
  - docs/VISION.md
related_future_work:
  - FW-007
  - FW-044
  - FW-053
  - FW-054
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-052: Configuration and Resource Advice

## Observation / Opportunity

On 26 December 2026 the maintainer chose Q05 option A for RFC-013. A
developer can learn why one configuration fails yet still need help
finding a configuration that fits the same application and target.
Option B would let development tools search across candidate configurations
and suggest changes for the developer to review.

For example, a 320 × 240 RGB565 full surface needs 153,600 raster bytes.
With a 4,096-byte raster limit and a policy restricted to full surfaces,
validation should explain the shortage. If the developer permits changing
that policy and the adapter supports four-row tiles, Advice could propose
tiled output at 2,560 raster bytes. It should show the policy change,
transfer implications, other resource limits and outstanding device checks.
The byte calculation alone establishes only the raster requirement.

## Why Deferred

Validation can explain the submitted inputs without searching for changes.
Useful advice also needs a definition of what the developer permits changing,
a way to compare candidates and credible evidence for the claimed benefit.

## Potential Value

Show a reproducible change from the original inputs, why it may help and
which constraints it preserves. Evaluate each candidate as a fresh assembly
through the same rules. Distinguish estimates, validated limits and measured
results. Report the scope of a search that found no suitable candidate.

## Current Non-goals

No automatic edits, relaxation of strict UI requirements, live reconfiguration
or retry inside Host validation. No guarantee of an optimal solution,
exhaustive search, hardware verification or support for a suggested variant.

## Revisit Triggers

- A named application and target have a reproducible rejection and a known
  working alternative that developers struggle to discover from diagnostics.
- A developer needs to compare permitted configuration changes against a
  concrete resource budget using reproducible cost evidence.

## Disposition

Captured without a milestone. A first exploration could compare a suggested
change with a known working configuration for one workload. Advice can
compare whole variants with Opaque settings. Generic inspection and editing
are independent options if a concrete comparison needs them.

## References

- [RFC-013 · Resource sizing and configuration validation](../rfcs/rfc-013-external-application-and-backend-integration.md#resource-sizing-and-configuration-validation)
- [GiftUI Vision · Make resource costs understandable and actionable](../VISION.md#make-resource-costs-understandable-and-actionable)
- [FW-007](fw-007-cost-aware-capability-planning.md) considers how to rank conforming implementations within a configuration.
- [FW-044](fw-044-resource-accountability-development-loop.md) considers how to attribute and compare predicted and measured costs.
- [FW-053](fw-053-inspectable-component-settings.md) considers read-only access to selected settings.
- [FW-054](fw-054-configurable-component-settings.md) considers permitted changes to a new request.
