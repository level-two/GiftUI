---
id: FW-061
feature: external-application-integration
title: Preset Storage Overrides
status: captured
authors:
  - codex
created: 2026-12-27
updated: 2026-12-27
source:
  - EXP-003
  - RFC-013
related_future_work: []
related_explorations:
  - EXP-003
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-061: Preset Storage Overrides

## Observation / Opportunity

A product may want to keep a supported preset and supply just its raster
buffer from a DMA region or a private pool. A fixed region can work even
on a Static path. The choice of supplier is independent of runtime growth.

## Why Deferred

A concrete adapter or board binding can already carry a product loan.
The first integrations can establish ownership, release and validation
without exposing a storage override for every preset component.

## Potential Value

Reuse a preset with existing memory or inject a refusal in a test. Compare
a typed loan with a local allocator that supplies the loan at construction.
Check whether the product can keep using its own pool during the session.

## Enablers

Keep the owner's requirements separate from the actual region and provider.
Preserve capacity, alignment, placement, permitted access and the release
condition through the same assembly checks. Return a loan after last use
on both failed startup and stop. A successful loan conveys no right to
destroy the lender's pool.

## Current Non-goals

No common provider, public allocator, preset override matrix or new lifetime
model. Concrete product bindings required by I4 remain in scope.

## Revisit Triggers

A product must fork a preset or duplicate its assembly solely to change
one storage source, or a required refusal test cannot substitute that source
through the existing binding.

## Disposition

Captured without a milestone. Start with one owner and one external client.

## References

- [RFC-013 · Mandatory reservations before activation](../rfcs/rfc-013-external-application-and-backend-integration.md#mandatory-reservations-before-activation)
- [EXP-003 · Host integration experience](../explorations/exp-003-runtime-profiles-and-allocation.md#host-integration-experience)
- [SPIKE-078 · Host integration](../spikes/spike-078-host-integration.md)
