---
id: FW-064
feature: external-application-integration
title: External Allocation Guarantees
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

# FW-064: External Allocation Guarantees

## Observation / Opportunity

A display adapter can copy a borrowed tile safely and still allocate a
completion record in a driver worker. A future product may need a guarantee
that includes this work, a client callback or a platform service.

## Why Deferred

The maintainer chose a framework guarantee for RFC-013 Q06.2. The current
Host can use explicit loans and existing driver contracts without imposing
a common allocation policy on external implementations. Reference targets
still need evidence for their actual builds and budgets.

## Potential Value

An integrator could determine whether a specific route can run with the
heap disabled or within a product budget, including failure and shutdown.

## Enablers

Use the existing owner and reservation information, bridge copy rules,
completion context and last-access conditions. Keep unknown costs visible.
The recording adapter and an actual transport can isolate the effect of
one substitution under the same workload. Build and target records identify
which implementation was exercised. No new runtime hooks are needed now.

## Current Non-goals

No mandatory external declarations of allocator behavior, monitoring or
certification. No change to memory safety, mandatory reservations, existing
target checks or adoption gates. [FW-060](fw-060-reusable-component-verification.md)
covers reusable verification tools.

## Revisit Triggers

- A named product needs a zero-heap or bounded allocation guarantee across
  an external boundary that existing target evidence cannot establish.
- A driver update or deferred callback causes an observed allocation failure
  or budget overrun that the current owner checks cannot localize.

## Disposition

Captured without a milestone. Start with one affected operation. Compare
the supplier's existing guarantee and a target check with a focused contract
extension. Consider enforcement only if a concrete gap remains.

## References

- [RFC-013 · Static allocation boundary](../rfcs/rfc-013-external-application-and-backend-integration.md#static-allocation-boundary)
- [Q06.2 review](../reviews/rfc-013/q06/README.md#q062--граница-zero-heap)
