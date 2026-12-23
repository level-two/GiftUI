---
id: FW-048
feature: external-application-integration
title: Platform-Specific Frontend Semantics
status: captured
authors:
  - codex
created: 2026-12-23
updated: 2026-12-23
source:
  - RFC-013
related_future_work:
  - FW-049
  - FW-050
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-048: Platform-Specific Frontend Semantics

## Observation / Opportunity

A platform team may need a new primitive, modifier or interaction inside
the standard GiftUI Frontend (option B). A controller that moves a viewport
while preserving touch interaction is one example. The team would need to
express the operation and maintain layout, clipping, publication and input
semantics across the visible revision change.

## Why Deferred

Existing View composition and transparent Backend optimizations cover simpler
cases. A concrete missing behavior should determine which owners need an
extension. The ability to declare support alone cannot implement that behavior.

## Potential Value

- A platform team could add a specialized operation while preserving the
  standard declaration model, state identity and lifecycle.

## Current Non-goals

- No public primitive registration, traversal override, new render command
  or third-party capability family in the current iteration.

## Revisit Triggers

- A team supplies a screen whose required behavior cannot be expressed
  through existing views or equivalent Backend work. Require a reproducible
  interaction and a target resource envelope. For the viewport example,
  press A, move B under the pointer and release. B must never activate.

## Disposition

Captured. Evaluate the smallest affected contracts first. A replacement
Frontend and new capability vocabulary are independent decisions.

## References

- [RFC-013, Frontend subsystem](../rfcs/rfc-013-external-application-and-backend-integration.md#frontend-subsystem)
- [Vendor scenarios and pointer checks](../reviews/rfc-013/q03/external-capability-families.md)
- [FW-020, declarative authoring](fw-020-declarative-extensibility.md)
- [FW-049, replaceable Frontend](fw-049-replaceable-frontend.md)
- [FW-050, provider-defined families](fw-050-provider-defined-capability-families.md)
