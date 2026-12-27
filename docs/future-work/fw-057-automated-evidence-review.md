---
id: FW-057
feature: external-application-integration
title: Automated Evidence Review
status: captured
authors:
  - codex
created: 2026-12-27
updated: 2026-12-27
source:
  - RFC-013
related_future_work: []
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-057: Automated Evidence Review

## Observation / Opportunity

An integrator or QA team maintaining several hardware variants may need
help identifying which checks to rerun after an override. A linked driver
can switch from copying to borrowing a buffer while the Swift package
version and rendered pixels stay the same.

## Why Deferred

The configuration owner can compare the actual inputs and document which
assumptions still hold. Maintaining a complete dependency model has a cost,
especially when drivers have private implementation details.

## Potential Value

A tool could flag affected lifetime, completion and shutdown tests while
explaining why an independent layout test remains relevant. It should flag
unknown dependencies for review and preserve the original test context.

## Enablers

Keep the target profile, workload, actual linked inputs, relevant unit and
session observations, limitations and check results available to the owner.
Record the reasoning when carrying evidence forward. No common ID is needed
to start with two reports and one known change.

## Current Non-goals

No validation cache, automatic support extension, mandatory machine-readable
dependency graph or inference that matching settings establish equivalence.
The configuration owner reviews evidence. The release owner decides claims.

## Revisit Triggers

- Manual review misses an affected check in a documented upgrade.
- Repeating unaffected device tests across variants causes measurable
  delays and a maintainer can supply an independently reviewed comparison.

## Disposition

Captured without a milestone. Compare a tool's suggested checks with the
owner's assessment for the changed archive and a shared-bus Input override.

## References

- [RFC-013 · Support claims and responsibilities](../rfcs/rfc-013-external-application-and-backend-integration.md#support-claims-and-responsibilities)
- [Q05 · Evidence applicability](../reviews/rfc-013/q05/README.md#применимость-доказательств)
- [C14 · Scope of verification](../reviews/rfc-013/checkpoint-3/contracts.md#c14)
