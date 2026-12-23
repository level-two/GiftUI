---
id: FW-049
feature: external-application-integration
title: Replaceable Frontend at Assembly
status: captured
authors:
  - codex
created: 2026-12-23
updated: 2026-12-23
source:
  - RFC-013
related_future_work:
  - FW-048
  - FW-050
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-049: Replaceable Frontend at Assembly

## Observation / Opportunity

A team with a platform-specific UI model or a different declarative language
may want to supply a complete Frontend at assembly (option C) while reusing
Host Core, platform execution, Input and Backend. Investigate what an independent
implementation must guarantee about state, publication, action routing,
frame offers, failure and retirement.

## Why Deferred

An independent logical Frontend in RFC-013 does not yet establish a stable
third-party implementation contract. A language adapter or a focused extension
may suffice. No second implementation currently needs qualification.

## Potential Value

- Several UI models could share the same platform integration and execution
  guarantees. A replacement Frontend could also offer its own extensions.

## Current Non-goals

- No live swap, shared state migration, mandatory generated graph, universal
  intermediate representation, foreign ABI or plugin loader.

## Revisit Triggers

- A team identifies a second Frontend, a representative screen and a target
  where translation or a local extension cannot preserve required semantics.
  Compare separate assemblies with the same Host Core and Backend. Include
  input during a revision change, backpressure, startup failure, stop with
  work outstanding and Static memory requirements where applicable.

## Disposition

Captured. Establish the minimum observable behavior at the session boundary
before choosing a representation. Options B and C may coexist.

## References

- [RFC-013, Frontend subsystem](../rfcs/rfc-013-external-application-and-backend-integration.md#frontend-subsystem)
- [Q03 and Q04 extension review](../reviews/rfc-013/q03/external-capability-families.md)
- [FW-035, generated graphs](fw-035-generated-view-graph-for-interchangeable-frontends.md)
- [FW-045, migration and compatibility](fw-045-frontend-neutral-migration-platform.md)
- [FW-048, semantic extensions](fw-048-frontend-semantic-extensions.md)
- [FW-050, provider-defined families](fw-050-provider-defined-capability-families.md)
