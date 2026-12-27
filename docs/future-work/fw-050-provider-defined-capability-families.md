---
id: FW-050
feature: capability-system
title: Provider-Defined Capability Families
status: captured
authors:
  - codex
created: 2026-12-23
updated: 2026-12-27
source:
  - RFC-006
  - RFC-013
related_future_work:
  - FW-048
  - FW-049
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-050: Provider-Defined Capability Families

## Observation / Opportunity

A platform supplier might need to publish a new semantic guarantee that
consumers can require during assembly. A future design could investigate
explicitly composing a supplier-defined family with GiftUI-owned families
while preserving deterministic selection, bounded storage and diagnostics.

## Why Deferred

The current catalogue and family definitions are owned by GiftUI. Suppliers
can contribute facts through defined roles. An external predicate over a
snapshot cannot add a family or influence an already completed selection.
Opening the catalogue would require reviewing ownership of vocabulary,
resolution rules, diagnostics and the snapshot contract.

## Potential Value

- A platform team could make a specialized graphics operation available to
  independent consumers without maintaining a private fork of the catalogue.

## Current Non-goals

- No supplier-defined family, field, role, resolver rule or snapshot entry
  in the current Host design. No second resolver or runtime registration.

## Revisit Triggers

- A supplier identifies a consumer, an executable implementation and a
  requirement that the existing roles and reviewed GiftUI vocabulary cannot
  express. Include a case where preferred path X lacks the required operation
  and path Y satisfies it. A viable design must select Y in one resolution
  and preserve equivalent results on Static targets and in validation tools.

## Disposition

Captured. Reconsider family ownership separately from the need for a new
Frontend operation. Confirm how the feature is expressed and executed before
designing an external declaration mechanism.

## References

- [RFC-006, resolution and evaluation](../rfcs/rfc-006-capability-system-architecture.md#resolution-and-evaluation-amendment--2026-12-23)
- [RFC-013, capabilities](../rfcs/rfc-013-external-application-and-backend-integration.md#capabilities-impact)
- [External family scenarios](../reviews/rfc-013/q03/external-capability-families.md)
- [FW-008, component traits](fw-008-generalized-component-traits.md)
- [FW-048, semantic extensions](fw-048-frontend-semantic-extensions.md)
- [FW-049, replaceable Frontend](fw-049-replaceable-frontend.md)
