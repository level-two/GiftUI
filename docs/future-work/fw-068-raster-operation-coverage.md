---
id: FW-068
feature: external-application-integration
title: Raster Operation Coverage
status: captured
authors:
  - codex
created: 2026-12-29
updated: 2026-12-29
source:
  - RFC-013
  - RFC-006
related_future_work: []
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-068: Raster Operation Coverage

## Observation / Opportunity

Should every supported raster stack cover all five operations, or could a
bounded UI workload establish a smaller required set at assembly? A settings
screen might never draw lines. The current requirement initializer accepts
only the full set, before resolution or screen admission.

## Why Deferred

On 29 December 2026 the maintainer deferred this choice. The current
SPEC-004 and SPEC-014 contracts support the planned integrations. The
initializer check alone demonstrates neither an excluded device nor a
resource saving. Analyzer qualification still requires complete coverage.

## Potential Value

A smaller set might admit a limited device or reduce linked code and
workspace. Existing enablers include typed operation sets, contributor
facts, bounded workload declarations and one resolution before activation.
Any narrower requirement would need to cover every reachable drawing path
of the admitted UI, including state changes and permitted alternatives.

## Current Non-goals

No change to the five-operation startup check, component selection,
screen admission or adapter contracts. No per-frame discovery or new
requirement inference in I4.

## Revisit Triggers

- An identified adapter can serve all reachable operations of a concrete
  workload but fails qualification solely for an unused operation.
- On a named Static target, measured Flash or RAM attributable to unused
  operations prevents an otherwise viable workload from fitting.

## Disposition

Captured. Revisit with the workload, adapter and negative coverage cases
before proposing changes to the capability and Backend contracts.

## References

- [RFC-013 application independence](../rfcs/rfc-013-external-application-and-backend-integration.md#application-independence)
- [RFC-006 resolution and evaluation](../rfcs/rfc-006-capability-system-architecture.md#resolution-and-evaluation-amendment--2026-12-23)
- [Analyzer dependency review and operation set check](../reviews/rfc-013/q03/client-composition.md#проверка-независимости-от-analyzer)
- [SPEC-004](../specs/spec-004-capability-contribution-and-resolution.md) and [SPEC-014](../specs/spec-014-backend-integration.md#capability-requirements)
