---
id: FW-062
feature: external-application-integration
title: Bounded Runtime Allocation
status: captured
authors:
  - codex
created: 2026-12-27
updated: 2026-12-27
source:
  - EXP-003
  - RFC-013
related_future_work:
  - FW-063
related_explorations:
  - EXP-003
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-062: Bounded Runtime Allocation

## Observation / Opportunity

A future integration might need a verified ban on heap allocation after
activation. Another might save idle RAM by acquiring optional workspace
on demand. Neither goal requires the application to supply an allocator.

## Why Deferred

Current owners can reserve mandatory capacity up front. A public policy
needs a workload that benefits and a way to verify all covered allocation
paths, including implicit allocations and driver calls.

## Potential Value

Compare a fixed cache inside reserved memory with an optional cache that
can grow and shrink under a cap. Replay the same workload with the cache
disabled, available and denied. Compare output, failure behavior, idle and
peak RAM including allocator overhead, first-use latency and frame time.
Reusing a fixed pool alone does not return its reserved bytes to the product.

## Enablers

Distinguish mandatory capacity from optional work. Keep logical limits,
physical reservations, allocation phase and last use identifiable per owner.
On an optional allocation failure the baseline path must still fit and
produce the same result. A cap alone cannot guarantee future availability.

## Current Non-goals

No new profile or public policy switch, relaxation of Static, change to
mandatory state retention, live component reselection or general optimizer.
Heap-backed strategies depend on a separate [profile decision](fw-063-additional-runtime-profile.md).

## Revisit Triggers

- A product requires a verified allocation cutoff after startup while
  retaining heap-backed construction.
- Measurements on a named target show that eager reservation prevents a
  workload from fitting or a fixed cache misses a frame-time budget.

## Disposition

Captured without a milestone. Evaluate each guarantee on the affected
owner and target before considering a shared configuration option.

## References

- [RFC-013 · Mandatory reservations before activation](../rfcs/rfc-013-external-application-and-backend-integration.md#mandatory-reservations-before-activation)
- [EXP-003 · Remaining unknowns](../explorations/exp-003-runtime-profiles-and-allocation.md#remaining-unknowns)
- [FW-044 · Resource accountability](fw-044-resource-accountability-development-loop.md)
