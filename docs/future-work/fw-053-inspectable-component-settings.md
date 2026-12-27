---
id: FW-053
feature: external-application-integration
title: Inspectable Component Settings
status: captured
authors:
  - codex
created: 2026-12-26
updated: 2026-12-27
source:
  - RFC-013
related_future_work:
  - FW-052
  - FW-054
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-053: Inspectable Component Settings

## Observation / Opportunity

A QA tool could compare selected settings across suppliers. For example,
two builds can have the same display contract while a supplier changed a
transfer limit. A read-only view could identify the requested value, the
effective value and the rule or override responsible for the difference.

## Why Deferred

The Opaque model already exposes contract facts and attributable failures.
No current check requires a generic reader for private settings.

## Potential Value

Help QA reproduce a difference without learning each supplier's tooling.

## Enablers

- Preserve the distinction between request and result, the responsible
  participant and references to the relevant build inputs under Q05.
- If revisited, test an opt-in, versioned description of selected fields,
  units, origins and unavailable values. Allow a build report to carry it
  off device. Compare two revisions where one field is absent.

## Current Non-goals

No mandatory reflection, runtime metadata, edit permission or disclosure
of all supplier settings. Inspection cannot establish device behavior.

## Revisit Triggers

QA or a simulator team has two reproducible builds whose relevant difference
cannot be located using contract facts, build records and owner diagnostics.

## Disposition

Captured without a milestone. First compare the two builds with a supplier
report before proposing a common format.

## References

- [RFC-013 · Composition inputs and effective configuration](../rfcs/rfc-013-external-application-and-backend-integration.md#composition-inputs-and-effective-configuration)
- [Q05 · Opaque](../reviews/rfc-013/q05/README.md#граница-opaque)
- [FW-052 · Configuration and Resource Advice](fw-052-configuration-and-resource-advice.md)
- [FW-054 · Configurable Component Settings](fw-054-configurable-component-settings.md)
