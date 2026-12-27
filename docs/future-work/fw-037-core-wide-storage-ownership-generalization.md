---
id: FW-037
feature: giftui-mvp-architecture
title: Core-wide Storage Ownership Generalization
status: captured
authors:
  - codex
created: 2026-10-13
updated: 2026-12-27
source:
  - docs/iterations/iteration-004-backend-and-application-integration.md
related_future_work:
  - FW-038
  - FW-022
  - FW-035
related_explorations:
  - EXP-002
  - EXP-003
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: ITERATION-004
---

# FW-037: Core-wide Storage Ownership Generalization

## Observation / Opportunity

A component can own physical storage while another controls a transaction
using it. Compare the lifetime and transfer requirements of concrete
consumers before choosing a common abstraction.

## Ownership and Transfer Model to Assess

For each boundary, identify who owns the resource, who may borrow or mutate it,
what ownership or access can transfer, when responsibility changes, and who
cleans up after success, refusal or failure, including cancellation and shutdown.
Use the same questions for frontend, backend, platform and PC simulator
compositions:

- **Ownership:** name the physical backing owner, semantic/state-machine owner
  and party responsible for eventual release; these need not be the same owner.
- **Borrowing and mutation:** identify permitted access, exclusivity and lifetime
  limits while ownership stays with the lender.
- **Transfer:** identify sender, recipient and the exact value or responsibility
  transferred. Moving a scoped access capability does not transfer its backing
  ownership or extend its lifetime. Transfer of presentation responsibility is
  also distinct from transfer of payload storage ownership.
- **Acceptance and cleanup:** identify the transfer point, what the sender may
  still access, and whether rejection returns the resource, retains it with the
  sender or destroys it. Account for post-acceptance failure and final release.

Keep these semantics separate from their Swift enforcement and physical storage
realization. Assess `borrowing`, `inout`/`mutating`, `consuming`/`consume`, concrete
`~Copyable` access or owner types, lifetime constraints and restricted construction.
`consuming` alone does not establish unique resource ownership; reference or
pointer aliases and copyable values need separate treatment. Distinguish compiler
checks from runtime validation and trusted implementation obligations.

Compare the [runtime profiles](../specs/spec-013-runtime-profiles.md)
and [Backend transfer rules](../specs/spec-014-backend-integration.md).
The implementation mechanism remains open for the new Host.

## Concrete contract cleanup findings — 2026-10-31

Eugene agreed to defer the reviewed cleanup until after ITERATION-003 and asked
to capture it here, in FW-038 and in the iteration-4 plan. This adds concrete
assessment inputs to I4-06; it does not select replacement contracts.

- **CC-01 — Overlapping configuration facts.**
  [HostStructuralConfiguration](../../Sources/GiftUIHostConfiguration/HostConfigurationValues.swift)
  supplies both limits and audit; the audit already contains limits, and
  [CheckedMVPHostConfigurationValidator](../../Sources/GiftUIHostConfiguration/CheckedMVPHostConfigurationValidator.swift)
  separately receives a profile-validation result containing an audit. Assess
  one authoritative checked representation after raw-input validation, reducing
  independently supplied copies and repeated consistency checks. Keep invalid
  input and mismatch tests at the boundary where raw descriptors enter.
- **CC-02 — Traversal adapters expose bookkeeping.**
  [SemanticExpansionTraversalOperations](../../Sources/GiftUISemanticCore/GiftUISemanticCore.swift)
  currently requires 17 methods and six mutable properties. Assess keeping control/failure bookkeeping with
  its owner while adapters supply only varying storage and application operations.
  Preserve shared traversal, concrete storage and checked backing lifetimes.
- **CC-04 — Incomplete descriptors propagate internally.**
  [RuntimeProfileLimitInputs and RuntimeStorageCapacities](../../Sources/GiftUIRuntimeCore/RuntimeProfileValidation.swift)
  expose many optional facts subsequently unwrapped and reconciled. Assess raw
  descriptors at the input boundary followed by complete owner-specific internal
  values. Preserve exact missing/invalid/insufficient input errors and their order;
  do not replace meaningful absence with guessed defaults.

The [I4 cleanup scope](../iterations/iteration-004-backend-and-application-integration.md#contract-cleanup-after-iteration-003)
covers the applicable parts of CC-01/02/04 for public integration and Analyzer.

## Why Deferred

I4-06 defines guarantees for the selected integrations. A common model for
the entire Core, interchangeable frontends and simulators needs additional
consumers with demonstrated common requirements.

## Potential Value

- Reduce accidental ownership coupling when a second frontend, backend or
  simulated platform composes production owners with different backing lifetimes.
- Reuse explicit ownership and lifetime evidence without making one target's
  pointer layout, region allocator or Swift adapter the universal Core contract.

## Current Non-goals

No universal owner protocol, allocator, language-independent Core or
simulator implementation.

## Revisit Triggers

- Two consumers require incompatible adapters for the same transfer.
- A separately prioritized FW-022 simulator or RFC-013 external integration
  encounters a reproducible ownership boundary that cannot compose the existing
  production owners without duplicating state or erasing lifetime guarantees.

## Disposition

Captured. Reassess common requirements when a trigger occurs.

## References

- [FW-022](fw-022-contract-accurate-embedded-target-simulator.md), simulator ownership and fidelity.
- [FW-035](fw-035-generated-view-graph-for-interchangeable-frontends.md), frontend graph opportunity.
- [EXP-002](../explorations/exp-002-backend-and-application-integration-shapes.md), integration alternatives.
- [EXP-003](../explorations/exp-003-runtime-profiles-and-allocation.md), allocation and lifetime scenarios across runtime profiles.
