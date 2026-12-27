---
id: SPEC-013
feature: giftui-mvp-architecture
title: Dynamic and Static Runtime Profile Contract
status: implementing
authors:
  - codex
created: 2026-08-27
updated: 2026-11-09
proposal:
  - PROPOSAL-003
  - PROPOSAL-005
  - PROPOSAL-006
  - PROPOSAL-007
related_rfcs:
  - RFC-015
  - RFC-012
  - RFC-002
  - RFC-004
  - RFC-005
  - RFC-008
  - RFC-009
  - RFC-010
  - RFC-011
  - RFC-014
related_adrs:
  - ADR-041
  - ADR-039
  - ADR-034
  - ADR-005
  - ADR-006
  - ADR-008
  - ADR-009
  - ADR-010
  - ADR-011
  - ADR-012
  - ADR-014
  - ADR-015
  - ADR-016
  - ADR-024
  - ADR-025
  - ADR-026
  - ADR-037
  - ADR-029
  - ADR-031
  - ADR-032
  - ADR-033
  - ADR-035
  - ADR-036
related_specs:
  - SPEC-001
  - SPEC-002
  - SPEC-003
  - SPEC-004
  - SPEC-005
  - SPEC-006
  - SPEC-007
  - SPEC-008
  - SPEC-009
  - SPEC-010
  - SPEC-011
  - SPEC-012
  - SPEC-014
  - SPEC-015
related_future_work:
  - FW-029
related_explorations: []
related_spikes:
  - SPIKE-003
  - SPIKE-004
  - SPIKE-007
  - SPIKE-008
supersedes: []
superseded_by: []
target_milestone: MVP
---

# SPEC-013: Dynamic and Static Runtime Profile Contract

> [I4–I5 Static transition](../reviews/rfc-013/q06/static-runtime.md) ·
> Target and evidence changes await owner review. This contract remains in force.

> **RFC-014 amendment approved — 2026-10-10.** Eugene explicitly approved the
> coordinated amendments presented in `9b2ff666` and requested a precisely scoped
> implementation plan. [Approval record](../iterations/iteration-003-review/rfc-014-spec-approval.md).
> The amendment section controls conflicts with the retained baseline realization.
> Earlier completed evidence applies to `53740a73`, not to this new implementation.

> **Current implementation status — 2026-10-03:** Eugene explicitly authorized this Specification's `implemented` transition after conformance review and the complete 72-check gate. [Human approval](../../Tests/ContractFixtures/SPEC001/Evidence/milestone-10/iteration-closeout-20261003/owner-transition-approval.md) supersedes earlier pending-transition statements; the approved contract is unchanged.

> **Amendment approved — 2026-10-02:** The maintainer explicitly accepted
> this amendment together with SPEC-015: the shared runner reports partial
> admitted-work mutation on failure and preserves the configured bounded
> application owner-failure sum. This revision is `approved` and authoritative.
> Implementation of the amendment has not begun. The pre-amendment baseline
> is preserved at Git revision `a7202dc5`. SPEC-001 T10.5/T10.6 still require
> the SPEC-013 Milestone 9 repair and validated owner handoff.

> **Implementation status:** Explicitly reapproved by the maintainer on
> 2026-09-12 and moved to `implementing` when T0.1 began on 2026-09-12. The
> approved amendment adds SPEC-008 render-workspace limits to the profile limit
> schema and storage audit. On 2026-09-12 the maintainer also explicitly
> approved correcting the compiler-invalid `borrowing var` spellings to
> ordinary read-only properties. This amended contract remains authoritative.
>
> On 2026-09-20, exact traversal of the approved SPEC-001 hierarchy exposed
> that structural semantic identities are not bounded by SPEC-006 semantic-
> node count. The maintainer explicitly approved and reapproved this SPEC-013
> amendment together with SPEC-015. The profile contract now carries and
> audits an independent semantic-structural occurrence limit; implementation
> remains in progress.
>
> On 2026-09-20, the maintainer explicitly approved the measured layout-
> capacity amendment after the production semantic-to-layout join traversed
> the fixed SPEC-001 hierarchy. The approved bound is 53 layout scopes. The
> corresponding profile-store projections are 2,120 layout-candidate bytes
> and 3,392 render-workspace bytes for Dynamic, and 1,696 and 2,544 bytes for
> Static. The amended contract remains authoritative and implementation
> remains in progress.
>
> On 2026-09-20, the maintainer explicitly approved the final measured
> production hierarchy capacities. The approved limits are 126 retained
> semantic structural occurrences, 98 layout scopes, 98 render semantic
> scopes, render traversal depth 13, semantic depth 34, and 50 modifier
> applications. The corresponding checked profile totals are 41,376 Dynamic
> bytes and 36,368 Static bytes. This amendment changes capacity values only;
> storage ownership and counting contracts are unchanged.

## RFC-014 runtime amendment

Amendment map and review: [RFC-014 specification review](../iterations/iteration-003-review/rfc-014-spec-amendment-review.md).

**Approved contract under ADR-035/036/037.** This section replaces generated expanded
semantic storage and retained Canvas-closure realization, extends limits/audits,
and defines scoped access in the existing cycle. Execution, failure carriers,
semantic publication versus accepted-offer Interaction commit, admission and
retry policy below remain unchanged. Old schema-3 byte projections are historical
controls, not the new record allocation plan or proof of fit.

### Scoped coordinator correction — approved 2026-10-11

[Explicit approval](../iterations/iteration-003-review/rfc-014-spec-approval.md#scoped-coordinator-constraint-amendment--2026-10-11)
permits `~Copyable, ~Escapable` conformers at GiftUIRuntimeProfileCoordinator
and the two inherited SPEC-009 admission/opportunity protocols. The declarations
below and directly necessary generic forwarding MUST preserve both permissions.
A scoped concrete coordinator remains tied to the actual borrowed owner storage.
Existing owned conformers remain permitted; associated types, signatures,
phase/failure/cleanup behavior and limits remain unchanged. RP-RD-002/003 and
RP-001/004/005/007/008/009/012 retain actual integration and four-configuration
lifetime evidence duties. SPEC-015's containing host lifetime remains separate.

### Limits, ownership and storage

Add these immutable package value types and required fields to RuntimeProfileLimits:

```swift
package struct RuntimeRecordLimits: Equatable, Sendable {
    package let maximumPathEntries: UInt16
    package let maximumPathDepth: UInt16
    package let maximumPathChildFanout: UInt16
    package let maximumPayloadBytesPerBank: UInt32
    package let maximumIdentityComponentsPerKey: UInt16
    package let maximumInteractionIdentityComponents: UInt32
}
package struct RuntimeModelLimits: Equatable, Sendable {
    package let maximumModelSlots: UInt16
    package let maximumOwningTickets: UInt16
    package let maximumFramePins: UInt16
    package let maximumModelCaptureBanks: UInt16
}
// Required additional RuntimeProfileLimits properties and initializer arguments:
// package let records: RuntimeRecordLimits
// package let models: RuntimeModelLimits
```

Existing maximumSemanticStructuralOccurrences bounds record occurrences in EACH
of the candidate and published banks. Path-prefix storage is independently bounded;
a path entry is not silently charged as a semantic node. Path fields and identity
component bounds must be nonzero and cover supported depth/fanout; payload capacity
covers the selected typed payload vocabulary. Model slots/tickets/pins are nonzero;
maximumModelCaptureBanks is one for analyzer and zero for counter-only composition.
Checked arithmetic and workload validation reject insufficient or inconsistent
limits before activation. Equal configured limits have equal failure outcomes
in Dynamic and Static; neither profile grows past them.

Both banks own initialized records, exact path tables and typed side pools.
Maintain separate counts, bank/revision identity and borrows. The interaction
component limit applies independently to each candidate/committed key pool. Canvas staging is
attempt-owned even when referenced by candidate records: release leaves no live
model-reading value in published semantics. Reuse/reset is legal only after all
borrows and acquired payloads end. Interaction owns separate candidate/committed
key component pools. Side pools may be specialized by finite types but may not
hide an expanded graph, own unbounded payloads or expose application offsets.

Static backing is stable, typed and allocated before activation. Dynamic may own
bounded objects with equivalent outcomes. Metadata, capture entitlement, application
tickets, registration references and frame pins are separately tracked. One frame
pin retains one distinct participating model, shared across its body/Canvas reads;
repeated reads do not consume another pin. A key is
not a pin. Logical ownership transfer and all pointer pointees must be valid from
partial construction through teardown. Caller storage outlives every model owner.
All mutation/read/discovery transitions follow SPEC-010; no global/task-local
lookup or lock is required to implement the serialized baseline.

Extend RuntimeStorageAudit with these UInt32 byte fields:
`semanticCandidatePathBytes`, `semanticPublishedPathBytes`,
`semanticCandidatePayloadBytes`, `semanticPublishedPayloadBytes`,
`identityMatchWorkspaceBytes`, `interactionCandidateIdentityBytes`,
`interactionCommittedIdentityBytes`, `modelMetadataBytes`, `modelOwnerBytes`,
`framePinBytes`. Existing semanticCandidate/PublishedBytes now count record
arrays/control only; canvasCallableBytes counts staged owned Canvas values and
runtime witness descriptors. Existing observable fields count associations and
registration, not the same model metadata again. Existing interaction record
bytes exclude newly separated key pools. TotalProfileBytes is the checked sum
of all profile-owned fields, including these additions, each allocation once.

Application/source/admission/model backing is classified by actual owner. Packed
transition backing remains exactly three disjoint 404 × 16 regions, counted once
in the complete host/application ledger, not again as a key/descriptor or spare
profile pool. Shared/reserved/overlaid memory requires proof that lifetimes are
disjoint; source/admission banks may NEVER overlay replacement model storage.
Stack/IRQ, alignment, static data, dispatch text and allocator overhead remain
separate explicit costs. Fixture 392/332-byte subtotals and the old 120,928-byte
estimate are not approved totals. SPEC-015 must validate the actual layout.

### Cycle and retirement order

| Phase | Required access and cleanup |
| --- | --- |
| Construction | Validate storage, schema, codecs, owner identities, limits and compiler contract before any client callback or service activation. Partial failure releases only acquired ownership. |
| Admission/mutation | Existing bounded queues; checked writes/replacement/reporting; preserve first failure and actual admitted-work mutation flag. |
| Derivation | Acquire frame ownership/mutation exclusion; begin candidate; bind State before body; end each read before child discovery; append records under Semantic Core. |
| Layout/draw | Pin candidate semantic bank; Layout borrows it without model access; each Canvas gets a fresh exact-key read, draws once and releases its payload. |
| Preflight/publication | All ordinary fallible checks precede semantic/association publication. Prepare Interaction candidate using owned copied keys and publishable target generations. End model reads at last use, not artificially at offer. |
| Offer | Owned geometry and governed render/layout views supply one synchronous offer. Publish no semantic rollback. Commit Interaction only on accepted offer; refusal/failure discards its candidate and preserves prior committed routing. |
| Finalize | Drop plan, staging, borrows and frame pins exactly once; keep surviving registration/application owners. Refusal keeps pending intent only. |
| Teardown | Stop admission/producers, drain active synchronous/IRQ handoffs, release attempt state, retire associations, invalidate identities and release backing last. |

The existing pipeline first-failure table still governs. No cleanup may reenter a
body/draw/action, offer twice or substitute a later error. A producer that refuses
before acquisition leaves its caller responsible for staged values. Successful
model replacement survives any later candidate/offer failure. Published semantic
bank retirement and committed routing retirement are independent lifetimes.

### Native Static typed-backed model construction — approved 2026-10-24

[ADR-041](../adrs/adr-041-native-static-typed-model-backing.md) and its
[explicit approval](../iterations/iteration-003-review/p08-native-typed-backing-approval.md)
replace only the Native Static generic owning-model construction requirement.
Native Static callers MUST supply stable, initialized concrete typed backing and
separate bounded ownership bookkeeping to the existing checked scoped factory.
Shared generic model/scoped operations, model/schema/owner/generation checks,
refusal/error ordering and cleanup remain unchanged. The caller MUST preserve all
backing ownership, initialization/alignment/bounds/disjointness and lifetime proofs;
a pointer descriptor alone remains insufficient.

The generic owning convenience is not the Native Static construction qualification
contract. This amendment does not remove or newly mark public APIs unavailable.
Embedded's existing owning path, shared scope representation and Dynamic behavior
remain unchanged. No factory signature, compiler pin or resource bound changes.

| Criterion | Required acceptance evidence |
| --- | --- |
| RP-TB-001 | Actual mandatory Native construction and matching component/host controls use caller-owned typed backing with the checked factory; migrate the common behavioral oracle, not its outcomes or observations. |
| RP-TB-002 | Populated-slot destruction, invalid limits/foreign ownership, early errors, repeated activation, tickets/registration retirement and backing-last lifetime retain exact refusal/cleanup semantics; compiler copy/escape negatives remain. |
| RP-TB-003 | Actual current callers and reached callees establish no rejected owning-convenience dependency or relocated metadata acquisition in backing setup, refusal, scoped operations or destruction. Setup and cleanup remain charged; symbol counts alone do not prove this. |
| RP-TB-004 | Preserve generic scoped-operation and Dynamic controls, Embedded behavior and all existing strict zero-heap, workload, stack/RAM/flash and complete-path obligations. New artifacts require exact applicability; no earlier resource total transfers automatically. |

### Compiler, capability and performance contract

For this migration, pin the approved project-local Swift 6.4 configuration
(official Swift 6.4.0 package and matching ARMv6 SDK) with LifetimeDependence and
Lifetimes, including required internal annotations. The
[2026-10-12 compiler-baseline correction](../iterations/iteration-003-review/rfc-014-compiler-baseline-correction.md)
records exact executable/package/SDK identities and its
[explicit approval](../iterations/iteration-003-review/rfc-014-spec-approval.md#swift-64-compiler-baseline-correction--2026-10-12).
It replaces the initial 6.3.2 pin without changing public semantics. Earlier
compiler receipts remain historical and cannot establish fresh 6.4 conformance.
Record exact executable identity, feature flags, target triple and optimization
for each build. This is the migration compiler baseline where older fixture
instructions name a different version; existing ABI, geometry and public behavior
constraints remain. Missing features fail before production compilation; generated
code may carry annotations, authored Presentation may not. No global toolchain
mutation or unchecked compatibility branch is allowed. Public-semantic changes
caused by a compiler upgrade return for a decision.

No capability/backend vocabulary changes. Backends never receive model keys,
FrameRead, Canvas values or application callbacks. Static construction and every
later phase allocate zero heap; linked rooted allocator reachability, not object
symbol presence/absence alone, establishes this. ARMv6 and Cortex-M4F/VFP calling
conventions require artifact verification. Native profile-selection flags on a
shared test bridge are not actual runtime-profile evidence.

Identity work must meet SPEC-006's O(N × K) bound. Report body temporaries,
recursive frames, concrete facade/value layouts, full feasible call-path stack
and IRQ overlap, all linked RAM/flash regions and Dynamic allocator costs.
Retain compact failure/result ceilings below and existing host/workload ceilings.
Layout/resource algorithm choices are implementation details within these limits;
unaccounted costs or exceeded limits fail acceptance, not trigger fallback.

### Approved concrete coordinator binding correction — 2026-10-11

Under [explicit human approval](../iterations/iteration-003-review/rfc-014-spec-approval.md#concrete-coordinator-binding-amendment--2026-10-11),
the common coordinator protocol removes only Storage, Handler and TargetAccess
associated requirements and their Model equality. Endpoint/Sink, ownership
suppressions, inherited admission/opportunity seams and operational members stay.
This supersedes the earlier correction's associated-types-unchanged restriction.

Concrete coordinator construction MUST bind actual RuntimeProfileStorage and
its validated audit, common Model/Schema for model/root/target scopes, and one
immutable finite action domain and statically known handler mapping whose
checked operations produce that Model.Mutation. Conformance to the common
protocol alone MUST NOT be presented as proof of those relationships. Compiler
negatives MUST reject mismatched Model/Schema, action domain and mutation type;
runtime checks MUST exercise actual audit/owner identity agreement, stale target
cancellation and exactly-once dispatch/reporting. Copy/escape controls remain.

Runtime retains this join in its existing owner/dependency graph. Existing
RFC-014 precedence selects the SPEC-011 checked-write realization over the
legacy raw-model callback spelling; finite typed handler semantics remain.
No new action API, type erasure, ownership registry, compiler upgrade, SPEC-015
host amendment or behavior/resource waiver is introduced by this correction.
Full phase/failure/publication/offer/cleanup obligations remain unchanged.

### RFC-015 scoped storage ownership — approved 2026-10-13

Under [accepted ADR-039](../adrs/adr-039-scoped-storage-ownership.md), the
[exact amendment packet](../iterations/iteration-003-review/rfc-015-spec-amendments.md)
is approved and applied here verbatim. [Approval provenance](../iterations/iteration-003-review/rfc-015-contract-acceptance.md)
retains the explicit maintainer instruction. The following additional criteria
remain unmet; the Specification remains implementing.

### S13.1 Physical owner, session and coordinator contract

A unique noncopyable P08TypedBackingOwner MUST reserve final typed geometry and
five disjoint bank regions, with private fixed-capacity initialized-object inventory
and lifecycle flag. Interaction transaction metadata exists once in scoped state;
physical bookkeeping and separately supplied host control MUST NOT duplicate it.
An immutable private P08SessionLifetime: ~Escapable token MUST depend on the actual
owner's typed exclusive borrow enclosing the callback. Each concrete geometry/C/R/H
access constructor has `@_lifetime(copy sessionLifetime)` and a borrowing token input.
The token may be copied only as immutable lifetime/provenance evidence. All accesses
retain this common lifetime through moves/exchanges/retirement, never only a pointer
local's lifetime. Trusted construction validates same-session provenance and distinct
banks before ready-for-offer; no cross-session exchange is client-callable.

```swift
fileprivate func initializeP08Backing(
    _ backing: inout P08TypedBackingOwner
) -> P08BackingInitializationFailure?
fileprivate func withP08Storage<Result>(
    backing: inout P08TypedBackingOwner,
    _ body: (consuming P08StorageSession) -> Result
) -> Result
```

These are nonthrowing internal operations; initialization failures and Result are
ordinary owned values. Checked initialization validates all capacities, identities,
schema, alignment and disjointness before initializing. It records successful objects
and unwinds precisely that prefix in reverse on failure, clearing the inventory.
No session exists on failure. Success leaves initialized/idle storage. A second
initialization cannot overwrite it. Factory activation is exclusive, invokes body once
synchronously, and performs no fallible physical initialization. No scoped Result,
throwing callback cleanup, scoped error or trap recovery is promised.

The trusted consuming body MUST install structured logical cleanup before activation
and every possible owned-failure return. It owns stop/drain, candidate resolution,
pins/registrations, retirement and reset; the factory owns enclosing physical borrowing.
Failure before host construction releases only acquired scopes. Body completion returns
storage to initialized/idle only after quiescence, complete reset and access scope end.
Fresh sessions cannot retain old counts/records/revision/phase/gesture capture; initial
role assignment is restored only with all banks empty. Generations still obey stale-action
rules. Failed cleanup forbids reuse/release under existing invariant-failure disposition.
Final idle release destroys original inventory once in reverse and releases regions last.

Static/Dynamic coordinators retain explicit ~Copyable & ~Escapable Binding/Admission/
Opportunity parameters, package admission/opportunity getters with private setters,
consuming constructor and `@_lifetime(copy binding, copy admission, copy opportunity)`.
`takeQuiescedOpportunity() -> Opportunity?` retains `@_lifetime(copy self)`; consuming
its Optional must retain every storage/model/semantic/control dependence. Dynamic
uses its existing concrete scope types; pointer erasure is forbidden. Storage sessions
do not replace model frame/read pins or alter existing phase/publication order.

Structural borrowing excludes overlapping access where provable; Swift runtime
exclusivity is required otherwise and its enforcement must be recorded per configuration.
Trusted session state also excludes reentry, physical aliases and callbacks accessing
banks. Dynamic shared mutable/COW aliases cannot exist during access; any owned copy
is independent before activation. No unchecked Sendable or disabled-exclusivity fallback.

### S13.2 Accounting and criteria

The ledger MUST identify every physical geometry/bank object, control, descriptor,
provenance and inventory field with owner/count/stride/alignment/padding/lifetime and
actual linked section or stack path. Role exchange cannot alter retained bytes or
physical destruction attribution. Include construction/body-return temporaries,
all nested helper frames and feasible IRQ overlap, Static zero heap and bounded Dynamic
allocation/overhead; no missing path is zero. Preserve all existing target limits,
three model transition banks, source/admission storage and timing obligations.

- [ ] **RP-SO-001:** Physical inventory reconciles each initialized address and complete
  retained bytes before/after swaps. Fault injection at each typed acquisition proves
  reverse successful-prefix destruction exactly once, no live Optional overlay and no
  duplicate control/bank owner; below/equal/above capacities follow S11.2.
- [ ] **RP-SO-002:** Both profiles exercise early returns before host, failed activation,
  failed candidate, commit, refusal, quiescence and a fresh session. Ordered transcripts
  prove once-only candidate resolution/cleanup, reset and no stale session state; physical
  release occurs after every scoped user and callback. Actual coordinator Optional moves
  and runtime/static exclusivity cases have positive twins and classified evidence.
- [ ] **RP-SO-003:** All four pinned configurations cover the whole carrier matrix;
  actual linked images/complete feasible stack/IRQ ledgers prove unchanged resource/ABI
  limits and Static zero heap, with matched Dynamic costs. Unmeasured fit stays unmet.

### Amendment acceptance criteria

- [ ] **RP-RD-001:** All storage families have measured count/stride/alignment and
  lifetime ownership, a checked total and below/equal/above capacity tests; no
  double-counted keys, hidden full capture, graph tree or fourth bank exists.
- [ ] **RP-RD-002:** Actual Dynamic/Static owners exercise every phase, failure,
  early acquisition, publication, accepted/refused offer, bank reuse and teardown
  with identical logical transcripts and exactly-once cleanup/no replay.
- [ ] **RP-RD-003:** Pinned four-configuration builds enforce lifetime negatives,
  separate schema/presentation/bridge boundaries, target ABI and typed errors.
  Actual linked Static images prove zero heap and complete stack/RAM/flash bounds;
  Dynamic reports matched allocations and specialization/dispatch costs.
- [ ] **RP-RD-004:** Existing limits and loaded frame/acquisition obligations hold
  for the migrated applications; any unproved complete-image/timing property stays
  an unmet acceptance item, with no new investigation automatically authorized.

## Summary

This Specification defines the two MVP runtime profiles beneath GiftUI's one
portable declarative model. `GiftUIRuntimeDynamic` and
`GiftUIRuntimeStatic` may use different storage, dispatch, and specialization
mechanisms, but they must coordinate the same semantic expansion, layout,
drawing-plan derivation, rendering, execution, observable-state, and
interaction contracts with identical observable results.

The contract makes every correctness-relevant store finite at its configured
limit in both profiles, validates concrete storage before the first cycle,
gives each attempt exclusive profile-owned workspaces, and defines one shared
recording conformance suite. It is reconciled with SPEC-012's generated Canvas
callable and inline-capture contract and with the coordinated SPEC-009 through
SPEC-011 approved amendments. It does not select a backend, target host,
production capacity values, or retry policy.

## Scope

This Specification covers:

- dynamic and static runtime-profile identity and selection;
- profile-owned live, candidate, queue, workspace, and committed storage;
- coordination of SPEC-006 through SPEC-012 in the SPEC-009 run cycle;
- dynamic and static realization of SPEC-010 observable state and SPEC-011
  interaction records;
- dynamic Canvas closure storage, static generated callable-ID and inline-
  capture storage, transient Path storage, and cycle-local plan storage
  required by SPEC-012;
- startup validation of the profile's declared structural capacities;
- exclusive workspace lifetime, reset, and failure cleanup;
- preservation and correlation of every focused owner result through the
  SPEC-009 generic failure-carrier boundary;
- profile-neutral result transcripts and cross-profile conformance; and
- static-profile source-generation, allocation, language-runtime, ABI, and
  resource evidence.

It applies to dynamic macOS, static macOS, dynamic Raspberry Pi/Linux, and
static nRF52840 configurations. The macOS profiles require macOS 26.0 or later
under [SPEC-015's approved deployment minimum](spec-015-host-configuration.md).
Connected-target assembly is downstream.

## Goals

- Preserve one portable Presentation source and one set of observable
  semantics across both profiles.
- Make every static correctness resource finite and inspectable before use.
- Prevent dynamic conveniences from becoming common semantic requirements.
- Compose approved focused contracts without duplicating their algorithms or
  vocabularies.
- Account separately for live, candidate, queued, attempt, routing, and
  generated-Canvas storage so no profile total hides overlapping lifetimes.
- Permit complete hardware-free conformance through recording endpoints and
  deterministic fixtures.

## Non-goals

- Selecting concrete backend, raster, surface, display, input, or transport
  implementations.
- Defining Wave 7 host presets, production capacity values, pacing limits, or
  fatal product policy.
- Adding public client APIs or runtime selection branches to portable views.
- Defining another semantic tree, layout algorithm, rendering vocabulary,
  failure taxonomy, capability family, or diagnostic control path.
- Selecting application fact types, action domain, handler, root target,
  surface, endpoint, wake adapter, failure policy, or retry limit for a
  production host.
- Requiring retained frames, retained Canvas plans, replay, tasks, threads, or
  asynchronous semantic evaluation.
- Treating current proof-of-concept runtime types as authority.

## Dependencies

The governing Proposals are accepted, the related RFCs are approved, and all
listed ADRs are accepted. SPEC-002 through SPEC-012 are approved; SPEC-012's
focused render-extension completion seam was explicitly approved on
2026-09-12. SPEC-014 is a downstream sibling contract and supplies no authority
here.

The runtime receives a validated exact text-resource package from SPEC-005, a
resolved capability snapshot from SPEC-004, and a synchronous frame endpoint
from SPEC-009. It does not own those contracts.

## Related ADRs

- [ADR-039](../adrs/adr-039-scoped-storage-ownership.md) governs the additive
  scoped-storage ownership contract above, preserving the existing decisions.
- ADR-005 and ADR-006 require one semantic, layout, operation-order, failure,
  state-lifetime, action-order, and publication meaning across storage
  profiles.
- ADR-008 fixes the acyclic package topology and prevents `GiftUI` from
  importing either runtime.
- ADR-009 requires checked integer geometry and deterministic exhaustion.
- ADR-010 through ADR-012 fix the serialized cycle, one-shot offer, and
  constant-space refusal-recovery behavior the coordinator realizes.
- ADR-014 through ADR-016 require bounded outcomes, layered disposition, and
  diagnostics that cannot affect correctness.
- ADR-024 through ADR-026 require structurally owned, bounded,
  profile-equivalent observable state.
- ADR-028, ADR-029, and ADR-031 require post-layout scoped Canvas invocation,
  transient Path/plan storage, and complete pre-offer validation.
- ADR-032 preserves the semantic-core-owned borrowed layout input; runtime
  profiles coordinate that edge but do not own or adapt it.
- ADR-033 fixes bounded action/model-target binding, generation replacement,
  final dispatch validation, and allocation-free static action storage.

## Terminology

**Profile**
: A compile-time-selected storage, composition, and dispatch realization.

**Profile storage**
: All runtime-owned live, staged, queued, workspace, committed, and recovery
  state needed by one assembled runtime.

**Attempt storage**
: Exclusive semantic, layout, drawing-plan, rendering, observable-candidate,
  and interaction-candidate storage used by one run cycle.

**Published storage**
: The semantic and observable-location state owned by the latest complete
  semantic revision. Layout, drawing-plan, and render work remain attempt-
  local; presentation-coupled geometry becomes committed routing only after
  acceptance.

**Committed routing storage**
: The hit regions, bound actions, generations, and presentation provenance
  made eligible only by an accepted frame.

**Storage audit**
: A deterministic startup report proving that every required store exists and
  meets the declared limits without exercising client code.

**Canvas callable storage**
: A bounded dynamic closure wrapper or static generated callable ID plus
  inline capture retained from semantic staging until that occurrence's
  post-layout invocation. Generated switch code is not part of this storage.

**Runtime owner failure**
: The exact finite sum of focused Semantic, Layout, Observable State,
  Interaction, and Drawing errors carried through SPEC-009 without generic
  translation.

## Public Contract

This Specification adds no public declaration to `GiftUI`.

Portable Presentation MUST compile with only `import GiftUI`, MUST use the
same source for dynamic and static profiles, and MUST NOT name, query, switch
over, or condition behavior on a runtime profile. Profile choice is made by
the target dependency graph and host composition before construction.

Static source generation is a build operation, not a second portable source
surface. Generated callable IDs, captures, observable slots, and action
specialization MUST remain absent from portable Presentation source and public
runtime selection.

Client-observable identity, state lifetime, evaluation order, layout,
operation order, Canvas invocation count, action behavior, failure effects,
semantic publication, and frame commit behavior MUST be identical for
equivalent inputs and limits. Greater dynamic storage does not permit a
different success result for a fixture configured with the same limits.

## Module Contract

`GiftUIRuntimeCore` owns the package SPI in this Specification, the common
coordinator sequencing, structural validation, storage-audit transcript, and
shared conformance fixture driver. It imports `GiftUI`,
`GiftUISemanticCore`, `GiftUILayout`, `GiftUITextResources`,
`GiftUIRenderLowering`, `GiftUIRenderCore`, `GiftUIExecution`,
`GiftUIObservableState`, `GiftUIInteraction`, and `GiftUIDrawing`.
It MUST NOT import a concrete backend, rasterizer, surface, platform, driver,
OS/RTOS, HAL, hardware target, host preset, or capability implementation.

`GiftUIRuntimeDynamic` and `GiftUIRuntimeStatic` each import
`GiftUIRuntimeCore` and the focused owners needed by their concrete storage.
They MUST NOT duplicate semantic expansion, layout, combined rendering,
execution, observable-state, or interaction algorithms. Neither runtime may
import the other.

The dynamic runtime MAY use retained classes, bounded heap-backed buffers,
and typed dictionaries internally. Dynamic convenience APIs remain in the
separate `GiftUIDynamicConveniences` product and lower to the same portable
contracts.

The static runtime MUST use fixed, generated, inline, or caller-supplied typed
storage. It MUST NOT depend on heap allocation, reflection, `Any`, arbitrary
existentials, Objective-C runtime facilities, task locals, tasks, threads,
exceptions, string structural paths, or dynamically growing collections.

For Canvas, the dynamic runtime MAY retain a bounded closure wrapper until
SPEC-012 invocation. The static runtime MUST stage only a nonzero generated
`UInt16` callable ID and fixed-layout inline capture, dispatch through one
complete `StaticCanvasCallableTable`, destroy each capture immediately after
invocation, and reject unsupported or over-limit capture source at build time.
It MUST NOT retain the source closure or use a heap-backed fallback box.

The first adapter above the focused owners and below host policy maps local
errors into SPEC-003 facts. `GiftUIRuntimeCore` MUST NOT import
`GiftUIFailureCore` or `GiftUIFailureExecution`; a sibling owner adapter that
imports both sides performs mapping and correlation.

The adapter MUST preserve the configured cycle owner-failure sum until mapping
and make the correlated failure available to total host policy independently of diagnostic
selection or delivery. Runtime profile code MUST NOT replace a focused error
with a generic profile error after construction.

## Types / APIs

```swift
package enum RuntimeProfileKind: UInt8, Equatable, Sendable {
    case dynamic = 0
    case `static` = 1
}

package struct RuntimeProfileLimits: Equatable, Sendable {
    package let semantic: SemanticExpansionLimits
    package let maximumSemanticStructuralOccurrences: UInt16
    package let layout: LayoutLimits
    package let render: RenderLimits
    package let renderWorkspace: RenderWorkspaceCapacity
    package let renderSink: RenderSinkCapacity
    package let maximumOrdinaryRenderOperations: UInt16
    package let execution: ExecutionLimits
    package let observableState: ObservableStateLimits
    package let interaction: InteractionLimits
    package let drawing: DrawingLimits
    package let staticCanvas: StaticCanvasLimits?

    package init?(
        semantic: SemanticExpansionLimits,
        maximumSemanticStructuralOccurrences: UInt16,
        layout: LayoutLimits,
        render: RenderLimits,
        renderWorkspace: RenderWorkspaceCapacity,
        renderSink: RenderSinkCapacity,
        maximumOrdinaryRenderOperations: UInt16,
        execution: ExecutionLimits,
        observableState: ObservableStateLimits,
        interaction: InteractionLimits,
        drawing: DrawingLimits,
        staticCanvas: StaticCanvasLimits?,
        profile: RuntimeProfileKind
    )
}

package struct RuntimeStorageAudit: Equatable, Sendable {
    package let profile: RuntimeProfileKind
    package let limits: RuntimeProfileLimits
    package let semanticCandidateBytes: UInt32
    package let semanticPublishedBytes: UInt32
    package let layoutCandidateBytes: UInt32
    package let renderWorkspaceBytes: UInt32
    package let canvasCallableBytes: UInt32
    package let pathWorkspaceBytes: UInt32
    package let drawingPlanBytes: UInt32
    package let observableLiveBytes: UInt32
    package let observableCandidateBytes: UInt32
    package let interactionCandidateBytes: UInt32
    package let interactionCommittedBytes: UInt32
    package let admissionQueueBytes: UInt32
    package let sealedBatchBytes: UInt32
    package let pointerStateBytes: UInt32
    package let coordinatorStateBytes: UInt32
    package let failureStateBytes: UInt32
    package let totalProfileBytes: UInt32
}

package enum RuntimeProfileValidationError: UInt8, Equatable, Sendable {
    case invalidLimits = 0
    case incompatibleLimits = 1
    case missingStorage = 2
    case insufficientStorage = 3
    case arithmeticOverflow = 4
    case staticCanvasTableInvalid = 5
    case invariantViolation = 6
}

package enum RuntimeProfileValidationResult: Equatable, Sendable {
    case valid(RuntimeStorageAudit)
    case invalid(RuntimeProfileValidationError)
}

package enum RuntimeOwnerFailure: Equatable, Sendable {
    case semantic(SemanticExpansionError)
    case layout(LayoutError)
    case observableState(ObservableStateError)
    case interaction(InteractionError)
    case drawing(DrawingProductionError)
}

package protocol RuntimeProfileStorage: ~Copyable {
    associatedtype StructuralIdentity: Equatable & Sendable
    static var profile: RuntimeProfileKind { get }
    var limits: RuntimeProfileLimits { get }
    borrowing func audit() -> RuntimeProfileValidationResult
    mutating func resetAttemptStorage()
    mutating func resetAllStorage()
}

package protocol GiftUIRuntimeProfileCoordinator:
    ~Copyable, ~Escapable, ExecutionAdmissionSink, ExecutionOpportunityRunner
{
    associatedtype Endpoint: SynchronousFrameEndpoint
        where Endpoint.Sink: DrawingOperationSink
    var profile: RuntimeProfileKind { get }
    var storageAudit: RuntimeStorageAudit { get }
    var executionContext: ExecutionContext { get }
    var isQuiescent: Bool { get }
    mutating func quiesce()
}
```

### Shared pipeline failure and mutation seam

`RuntimeOwnerFailure` remains the exact framework-focused sum above. A
framework-only coordinator uses it directly. An application integration MAY
configure a finite, statically known `Equatable & Sendable` owner-failure sum
containing an exact `RuntimeOwnerFailure` and its application-owned rejection
enum. The containing sum and application mappings belong above Runtime Core;
Runtime Core MUST NOT import application modules or name application cases.
An application rejection MUST NOT be converted to an execution invariant,
rendering failure, or diagnostic-only value. The configured sum MUST contain
only inline bounded values and meet the unchanged SPEC-009 storage ceilings.

The common runner and both profile bindings preserve the same configured
`OwnerFailure` throughout all stages and their returned failure record. The
Execution coordinator forwards `Opportunity.OwnerFailure` without restricting
it to `RuntimeOwnerFailure`. First-failure storage retains the configured sum
and original execution context; it MUST NOT narrow it to a framework case.
Framework-only owners remain valid without an application failure type.

The shared pipeline package SPI has these failure-bearing shapes:

```swift
package enum RuntimePipelineStepResult<OwnerFailure: Equatable & Sendable>:
    Equatable, Sendable {
    case advanced
    case failure(RunCycleFailure<OwnerFailure>)
}

package enum RuntimePipelineMutationResult<OwnerFailure: Equatable & Sendable>:
    Equatable, Sendable {
    case applied(Bool)
    case failure(RunCycleFailure<OwnerFailure>, mutationApplied: Bool)
}

package enum RuntimePipelinePublicationResult<OwnerFailure: Equatable & Sendable>:
    Equatable, Sendable {
    case published(RuntimePipelinePublication)
    case failure(RunCycleFailure<OwnerFailure>)
}

package enum RuntimePipelineOfferResult<OwnerFailure: Equatable & Sendable>:
    Equatable, Sendable {
    case accepted(PresentationRevision)
    case noChange
    case backpressured
    case retryableRefusal
    case nonRetryableRefusal(FrameRefusalOrigin)
    case failure(RunCycleFailure<OwnerFailure>)
}

package struct RuntimePipelineFailureRecord<OwnerFailure: Equatable & Sendable>:
    Equatable, Sendable {
    package let stage: RuntimeCompletePipelineStage
    package let failure: RunCycleFailure<OwnerFailure>
    package let publication: RuntimePipelinePublication?
    package let disposition: RuntimePipelineDisposition
}

package enum RuntimeCompletePipelineResult<OwnerFailure: Equatable & Sendable>:
    Equatable, Sendable {
    case completed(RuntimePipelineCompletion)
    case failed(RuntimePipelineFailureRecord<OwnerFailure>)
}
```

`RuntimeCompletePipelineOwner` declares
`associatedtype OwnerFailure: Equatable & Sendable = RuntimeOwnerFailure`.
Its fallible methods return the corresponding shape specialized with
`OwnerFailure`. `RuntimeCompletePipeline.run`, `rejectInactive`, and both
profile bindings' `runActivePipeline` return
`RuntimeCompletePipelineResult<Owner.OwnerFailure>`. The successful completion,
disposition, publication, cleanup ordering, and stage numbering are unchanged.

On both mutation result branches, `mutationApplied` reports whether any
admitted effect has already been applied in this cycle. It is false for a
rejection before any application and true if application progressed before
failure. The owner MUST return the actual progress, not assume all failures
occur before mutation or mark every failure as mutated. The common runner
uses this value when finalizing failure and preserves the exact failure value.
No rollback or effect replay is introduced.

`RuntimeProfileLimits.init` returns `nil` unless every contained value is
valid and these relations hold:

- `maximumSemanticStructuralOccurrences` is nonzero and is at least
  `semantic.maximumSemanticNodes`;
- `semantic.maximumActionOccurrences <= interaction.maximumActions`;
- `interaction.maximumActions <= execution.maximumCommittedActions`;
- `interaction.maximumHitRegions <= interaction.maximumActions`;
- `execution.maximumSemanticActions <= execution.maximumInputEvents`;
- `layout.maximumPositionedGlyphs <= render.maximumPositionedGlyphs` and
  `layout.maximumPositionedGlyphs <= renderSink.maximumPositionedGlyphs`;
- `layout.maximumScopes <= renderWorkspace.maximumLayoutScopes` and
  `layout.maximumTextLines <= renderWorkspace.maximumTextLines`;
- `drawing.maximumCanvasOccurrences <= semantic.maximumSemanticNodes` and
  `drawing.maximumCanvasOccurrences <= layout.maximumScopes`;
- `maximumOrdinaryRenderOperations` fits both render and sink operation limits;
- the checked sum of `maximumOrdinaryRenderOperations` and
  `drawing.maximumNormalizedStrokeOperations` fits both render and sink
  operation limits;
- the contained Observable State and Drawing limits already enforce their
  registration/location, association/location, and stroke/plan relations; and
- `staticCanvas` is non-`nil` exactly for `.static`.

`maximumOrdinaryRenderOperations` is the configured upper bound for SPEC-008
fill and nonempty glyph-group operations and excludes SPEC-012 straight-line
strokes. Wave 7 derives production values from the approved workload; a zero
value is valid only for a drawing-only fixture.

`renderWorkspace` is the complete SPEC-008 structural capacity required by the
admitted host workload. Its semantic-scope and traversal-depth fields are not
derived from SPEC-006 `maximumSemanticNodes` or `maximumDepth`: SPEC-008 counts
structural wrappers and modifier scopes that those two limits intentionally do
not count. Profile storage MUST expose a render workspace whose
`structuralCapacity` equals `limits.renderWorkspace`; inaccessible physical
headroom does not change the configured value.

`maximumSemanticStructuralOccurrences` is the complete profile-storage bound
for SPEC-006 structural identities, including custom-body, fixed-child,
conditional, optional-presence, and declaration-role path occurrences retained
by the candidate or published semantic representation. It is independent of
`semantic.maximumSemanticNodes`, which counts only semantic primitive/action
occurrences, and independent of SPEC-008 render semantic scopes. Candidate and
published storage expose this concrete capacity as
`semanticCandidateStructuralOccurrences` and
`semanticPublishedStructuralOccurrences` in `RuntimeStorageCapacities`;
validation rejects a missing or smaller value before client traversal. Hosts
derive the production value from the greatest complete portable hierarchy
shape admitted by their approved workload.

For the approved Signal Analyzer workload, the diagnostic-present maximum
retains 126 semantic structural identities and its coherent production render
projection contains 98 semantic scopes and 98 resolved layout scopes at render
traversal depth 13. The required `layout.maximumScopes` and
`renderWorkspace.maximumLayoutScopes` values are therefore 98, while
`renderWorkspace.maximumSemanticScopes` is independently 98. The associated
exact profile-store projections use the established per-record representation
sizes:

| Profile | Semantic candidate | Semantic published | Layout candidate | Render workspace | Total profile storage |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dynamic | 4,032 bytes (126 x 32) | 4,032 bytes (126 x 32) | 3,920 bytes (98 x 40) | 6,272 bytes (98 x 64) | 41,376 bytes |
| Static | 3,024 bytes (126 x 24) | 3,024 bytes (126 x 24) | 3,136 bytes (98 x 32) | 4,704 bytes (98 x 48) | 36,368 bytes |

All other Signal Analyzer audit fields retain their schema-3 approved values.
The totals are checked sums, not independent limits or discretionary headroom.

Validation compares concrete storage capacities to every contained limit and
performs checked byte summation. A missing or smaller store fails; validation
does not clamp limits or borrow unused capacity from an unrelated store.

Every audit field is the exact exclusive byte extent owned by that family.
Fields MUST NOT overlap or count a byte twice. If non-simultaneous families
share an overlay, the complete extent is charged to its owning lifetime and
the other field is zero; evidence names that ownership. `canvasCallableBytes`
includes wrappers or IDs/captures but excludes generated code.
`coordinatorStateBytes` includes identities, wake state, mutation-result slot,
pending presentation intent, phase, and quiescence. `failureStateBytes`
includes exact focused and correlated correctness state, never diagnostics.

`totalProfileBytes` is the checked sum of every preceding byte field and
excludes backend, text resources, capabilities, host policy/adapters, stack,
executable image, and generated code. Dynamic allocator bookkeeping is
reported separately. Overflow returns `.arithmeticOverflow`; fields never
saturate.

For `.static`, `audit()` validates the Canvas table without client invocation:
case count is nonzero and within `StaticCanvasLimits`, IDs
`1...callableCaseCount` are covered exactly once, and each exact capture size
is present and within its limit. Startup mismatch is
`.staticCanvasTableInvalid`. During staging, zero/out-of-range IDs or a capture
size that disagrees with its generated case return
`.drawing(.invariantViolation)` through `RuntimeOwnerFailure` before body or
Canvas invocation. Unsupported capture source is a SPEC-012 build error and
has no runtime fallback.

`resetAttemptStorage` discards only incomplete cycle-local semantic, layout,
drawing, render, and candidate-routing state. It MUST NOT erase applied model
mutations, published semantic state, live observable locations, queued later
facts, committed routing state, operational health, or pending presentation
intent. `resetAllStorage` is legal only before first use or after quiescence
and teardown.

`quiesce()` is synchronous, non-suspending, and idempotent. Idle quiescence
refuses later admission, cancels pointer sources, detaches observable
registrations, releases queued and committed routing state, and sets
`isQuiescent`. During a cycle it first refuses new admission; the active cycle
performs only mandatory containment/finalization and then the same teardown.
It MUST NOT start another cycle, offer a frame, invoke a handler, or call a
diagnostic sink merely to quiesce.

## Behavior

### Construction and validation

The host constructs exactly one profile storage and coordinator. Before first
admission or opportunity, profile validation performs these checks in order
and stops at the first failure:

1. every focused limit value was constructed successfully;
2. every `RuntimeProfileLimits` cross-relation holds;
3. every required storage family exists and reports concrete capacity,
   including all four SPEC-008 render-workspace fields;
4. each capacity covers its configured limit, and the render workspace reports
   `structuralCapacity == limits.renderWorkspace`;
5. every audit field and exact checked total are representable; and
6. for `.static`, generated Canvas table, ID, capture-size, and coverage
   metadata are complete.

The later host-configuration gate validates exact text resources, the complete
SPEC-012 B2 workload declaration, the resolved SPEC-004
`rasterPresentation`, immutable action/target assembly, endpoint
compatibility, total retry/pacing policy, and target-required facilities. A
profile audit neither repeats nor substitutes for those facts.

A failed check rejects construction. No client body, Canvas closure, model
attachment, input or wake callback, policy hook, or backend offer occurs
during profile validation. Unsupported static Canvas capture is rejected at
build time before this sequence.

The coordinator retains the immutable limits and successful audit for its
entire lifetime. Storage capacity cannot shrink after validation. Dynamic
growth beyond a configured limit is prohibited even when memory is available.

### Run-cycle coordination

Each opportunity follows this exact order:

1. enter SPEC-009 admission, seal the bounded prefix, and allocate a cycle ID;
2. apply admitted pointer, state-change, completion, and semantic-action work
   at most once in `.mutating`;
3. freeze observable mutation and enter `.deriving`;
4. call SPEC-010 `beginCandidate`, then expand through SPEC-006's state-aware
   traversal, performing each `encounter` before its owning body;
5. run SPEC-007 layout by borrowing the complete successful Semantic Core
   layout view into profile-owned resolved storage;
6. derive the SPEC-012 plan in painter order, releasing each dynamic closure or
   static inline capture exactly once immediately after invocation and before
   publication;
7. preflight the combined SPEC-008/SPEC-012 stream against the immutable plan,
   ordinary-operation bound, render limits, render-workspace limits, and sink-
   capacity lower bound;
8. build and finish the SPEC-011 Interaction candidate, obtaining the exact
   SPEC-010 `publishableTargetGeneration` after encounter, appending in
   semantic order, and reserving required SPEC-009 action generations;
9. for a changed complete candidate, atomically publish semantics and call
   SPEC-010 `finishCandidate(.publish)`; for unchanged presentation recovery,
   prove no observable association changed, discard the observable candidate,
   and reuse the latest semantic revision;
10. allocate the candidate frame and presentation revision and call the
    SPEC-009 endpoint at most once;
11. stream through `CanvasRenderProducer.produce` to the endpoint's
    `DrawingOperationSink`, then commit or discard routing according to offer;
12. apply mandatory refusal/failure effects; and
13. finalize, release every borrow, clear focused-failure storage, and reset
    attempt storage.

An earlier failure skips every later fallible stage except mandatory
containment, disposition, finalization, and wake bookkeeping. Client actions,
admitted facts, and model mutations are never replayed. Failure before
publication discards all candidate products, preserves applied state as dirty,
and schedules paced rederivation. A begun Observable State candidate finishes
with `.discard`; a begun Interaction candidate resolves `.discard`; every
Canvas callable/capture is released; and each acquired plan/layout/render
workspace resets once. Failure or refusal after publication never rolls the
semantic revision back.

### Storage ownership and borrowing

At most one run cycle and one attempt may be active. Workspace acquisition is
exclusive and reentry returns the focused owner's reentrancy failure. Every
borrow from semantic, layout, resource, drawing-plan, operation, action, or
observable storage ends at the boundary fixed by its owning Specification.

No profile may retain a dynamic Canvas closure or static inline capture after
that occurrence's invocation, a Path outside `withPath`, a drawing plan after
finalization, an operation/glyph after synchronous offer, or an aborted
Interaction candidate. Generated callable code/data may remain read-only but
retains no occurrence capture. Refusal recovery retains only SPEC-009
`PresentationPendingIntent`.

Candidate and committed storage are distinct. An accepted offer atomically
publishes the reserved presentation revision and candidate routing records.
Every other offer result discards the candidate records without disturbing
the prior committed set.

### Profile equivalence

Given the same portable root, exact resources, limits, initial model values,
admitted fact sequence, pointer sequence, capability result, endpoint script,
and host policy, both profiles MUST produce identical:

- exact `RuntimeOwnerFailure`, correlated SPEC-003 fact, mandatory
  disposition, residual-policy input, and returned cycle-result sequence;
- semantic identities, state preservation/removal, and model generations;
- layout summaries, bounds, clips, lines, and positioned glyphs;
- Canvas symbolic callable token, invocation/release count, plan summary, and
  normalized operations;
- painter-ordered recording transcript and frame provenance;
- action generations, hit resolution, dispatch, and cancellation;
- publication, commit/abort, pending-intent, wake, and quiescence transitions.

Storage addresses, allocation strategy, concrete type layout outside specified
bounds, profile-private capture bytes, generated-code addresses, and
diagnostic volume are not compared.

## State / Lifecycle

```text
unvalidated -> validated -> idle <-> active cycle -> quiescent -> torn down
       \-> rejected

active cycle:
admitting -> mutating -> deriving -> publishing -> offering -> finalizing
```

Only `validated` may enter `idle`. Rejected construction exposes its bounded
validation error and owns no active model registration or backend borrow.
Quiescence refuses new work as unavailable, cancels pointer captures, detaches
observable registrations during teardown, and permits `resetAllStorage` only
after no borrow or callback can remain.

## Capability Requirements

The runtime consumes one immutable SPEC-004 snapshot. It does not contribute
or resolve capabilities and does not cache concrete component identities in
portable storage. Missing `rasterPresentation` rejects startup. Runtime health
does not mutate the snapshot.

SPEC-012 drawing structural capacity and SPEC-004 semantic presentation are
independent conjunctive startup facts. This runtime validates only its owned
structural half; Wave 7 host configuration joins both.

## Backend Requirements

The coordinator is generic over one SPEC-009 `SynchronousFrameEndpoint` whose
sink conforms to SPEC-012 `DrawingOperationSink`. It may observe only sink
capacity during the body call and the returned `FrameOfferResult`. It MUST NOT
inspect concrete raster, surface, encoding, display, driver, platform, or
hardware identity and MUST NOT retain or replay the operation payload.

## Error Handling

Profile validation errors occur before a cycle and map through the owner
adapter as follows:

| Local error | condition | origin | scope | containment |
| --- | --- | --- | --- | --- |
| `invalidLimits`, `incompatibleLimits` | `.invalidValue` | `.hostComposition` | `.runtime` | `.contained` |
| `missingStorage`, `insufficientStorage` | `.capacityExhausted` | `.hostComposition` | `.runtime` | `.contained` |
| `arithmeticOverflow` | `.arithmeticOverflow` | `.foundation` | `.runtime` | `.contained` |
| `staticCanvasTableInvalid` | `.invariantViolation` | `.hostComposition` | `.runtime` | `.safetyNotProven` |
| `invariantViolation` | `.invariantViolation` | `.hostComposition` | `.runtime` | `.safetyNotProven` |

During execution, the coordinator wraps Semantic, Layout, Observable State,
Interaction, or Drawing errors in the exact `RuntimeOwnerFailure` case and
preserves that value directly or inside the configured application sum in
`.focusedOwner` through SPEC-009. Application rejections retain their exact
application case in the same carrier, including rejection after partial
mutation. Execution, rendering, and endpoint
failures retain their SPEC-009 cases. The owning adapter maps the exact value;
no profile-generic failure or diagnostic side channel is permitted.

A mutation-stage failure before any applied work leaves semantic disposition
unchanged and adds no semantic-dirty wake reason. The same failure after any
applied work leaves semantic disposition dirty and records `.semanticDirty`
for paced rederivation. Both paths skip all later fallible stages and execute
mandatory cleanup, disposition, and finalization once. Dirty state and a wake
reason do not authorize execution while quiescent or override mandatory
containment, residual policy, or `.safetyNotProven` handling.

Profile detection order is the six-step construction sequence. Host
composition then checks text resources, structural workload, capability,
action/target assembly, endpoint compatibility, and total policy. Within a
cycle, focused owners retain their internal precedence; between owners, the
first failure in stage order wins. Later cleanup failure is secondary and may
widen containment only when its owner requires it. Diagnostics remain optional
and cannot alter any result.

| Detecting stage | Required cleanup before finalization |
| --- | --- |
| observable binding or semantic expansion | discard Semantic candidate; `finishCandidate(.discard)`; release staged Canvas values without invocation |
| layout | reset Layout candidate and discard preceding Semantic/Observable candidates |
| Canvas invocation or plan | release active callable/capture; discard/reset plan, Layout, Semantic, and Observable candidates |
| combined render preflight | reset render workspace; discard/reset plan and preceding candidates |
| Interaction build/generation | `resolveCandidate(.discard)`; discard/reset preceding candidates/workspaces |
| offer production/endpoint failure | preserve published semantics; abort and discard Interaction candidate; reset plan/render/attempt storage |
| accepted offer | commit Interaction under the reserved presentation revision, then reset attempt storage |

No cleanup row authorizes a second body, handler call, Canvas invocation,
endpoint offer, or focused-error mapping.

## Performance Requirements

All per-attempt operations are bounded by the supplied limits. Static runtime
construction and every later operation use zero heap allocations.
The static build contains no forbidden runtime facility listed in Module
Contract. Dynamic conformance fixtures enforce the same logical limits and
must not use unbounded history or retry storage.

`RuntimeOwnerFailure` MUST occupy no more than 2 bytes on every supported
compiler and therefore satisfies SPEC-009's `OwnerFailure` ceiling. It contains
no reference, existential, closure, string, or diagnostic payload.

An application-composed cycle `OwnerFailure` MUST occupy no more than 4 bytes;
`RunCycleFailure<OwnerFailure>` no more than 8 bytes; and
`RunCycleResult<OwnerFailure>` no more than 72 bytes, as already required by
SPEC-009. Measure every production specialization under each supported
toolchain. Generic specialization MUST NOT introduce heap allocation, boxed
errors, escaping captures, or an additional retained replay buffer. Include
changed first-failure storage in the checked profile audit and remeasure the
assembled binary against unchanged host ceilings before closing the join.

For each supported toolchain, evidence MUST report separately:

- each `RuntimeStorageAudit` field and checked total;
- maximum stack depth and bytes for construction, admission, derivation,
  Canvas invocation, rendering, offer, and finalization;
- heap allocations and peak heap bytes, with both zero for static;
- dynamic allocator bookkeeping separately from profile-owned bytes;
- text/resource, capability, backend, and host bytes excluded from the total;
- generated Canvas code size and greatest inline capture size separately from
  `canvasCallableBytes`;
- linked text, read-only data, writable data, BSS, and total image deltas; and
- cycle time for the shared small fixture and approved Signal Analyzer fixture.

The static host fixture and nRF build MUST prove no allocation entry point,
`any Error`, reflection, Objective-C, task, thread, exception runtime,
arbitrary existential registry, or closure-box symbol is linked from the
runtime-profile path. nRF evidence verifies Cortex-M4F hard-float attributes;
Raspberry Pi evidence verifies `armv6-unknown-linux-gnueabihf` rather than
ARMv7 or AArch64.

## Compatibility

This draft creates package SPI, not public ABI or serialized data. Raw profile
values are stable only within this contract. Dynamic and static profiles must
compile from the same portable application source; profile-specific imports
in Presentation are nonconforming.

The partial-mutation/failure amendment changes package SPI: failure-bearing
pipeline values require their owner-failure type argument; mutation failures
require the explicit progress bit; and coordinator/profile wrappers must
forward the configured owner-failure type. Existing framework-only fixtures
specialize with `RuntimeOwnerFailure`. SPEC-015's opportunity result must
forward the same type; erasing it at the host boundary is nonconforming.

The render-workspace and semantic-structural amendments are source-breaking
package-SPI changes. Existing `RuntimeProfileLimits` construction and profile
storage conformances MUST supply the explicit `renderWorkspace`,
`maximumSemanticStructuralOccurrences`, and matching candidate/published
structural capacities before they can compile or validate against the amended
contract. No default is permitted because neither render structure nor
retained semantic structure can be derived from existing SPEC-006 limits.

Adding a third profile, asynchronous semantics, replayable frames, or a new
public selection mechanism requires normal lifecycle review. Internal storage
may change without contract change when all behavior, limits, audits, and
conformance evidence remain equivalent.

## Testing Requirements

The checked-in shared suite MUST instantiate the same fixture scripts against
both profiles with identical artificial limits. It requires:

- exact-limit and first-excess tests for every contained limit;
- independent exact-limit and first-excess tests for candidate and published
  semantic structural-occurrence capacity;
- independent exact-limit and first-excess tests for all four render-workspace
  fields, including structural wrappers, modifier depth, and empty text lines;
- startup audit missing/small/overflow/incompatible-table tests;
- semantic identity, branch replacement, state preservation/removal, and
  failed-derivation fixtures;
- admitted-work rejection before mutation and after one or several applied
  effects, with exact failure/context, dirty-state/wake disposition, skipped
  later stages, once-only cleanup/finalization, and a subsequent rederivation
  proving no effect replay;
- equal Dynamic/Static application-rejection transcripts, including the
  production capture-revision mismatch and reserved-failure capacity cases,
  exact owner normalization with diagnostics disabled, and mandatory
  containment/quiescence checks;
- layout and render golden transcripts;
- Canvas dynamic-closure/static-ID staging, inline captures, invocation/release,
  typed-throws cleanup, Path snapshot, plan discard, and recovery fixtures;
- action generation, hit order, model replacement, stale input, and disabled
  behavior fixtures;
- queue seal, late arrival, reentrancy, coalesced wake, refusal, backpressure,
  retry exhaustion, and quiescence fixtures;
- borrow-poisoning fixtures proving no escaped Canvas, Path, plan, operation,
  glyph, resource, action, model, or endpoint storage;
- differential transcript comparison with zero semantic tolerance; and
- dependency tests rejecting imports in both directions prohibited above.

Static-only tests MUST compile and link with Embedded Swift restrictions,
exercise generated observable and Canvas tables, prove exact callable
coverage, scan for forbidden symbols, and report zero allocation. Dynamic-only
tests MAY inspect release/deinitialization but cannot weaken common behavior.

The repository MUST provide `scripts/contracts/run-spec-013.sh` with these
exact evidence modes:

```text
scripts/contracts/run-spec-013.sh --profile macos-dynamic
scripts/contracts/run-spec-013.sh --profile macos-static
scripts/contracts/run-spec-013.sh --profile raspberry-pi-armv6
scripts/contracts/run-spec-013.sh --profile nrf52840-embedded
```

Each report records repository revision/dirty state, compiler/SDK/target,
complete command, limits, audit, high-water counts, stack, allocation, section
sizes, timing, transcript digest, and pass/fail per fixture. Cross-build and
ELF inspection are hardware-free and MUST NOT be described as connected-board
execution.

Connected Raspberry Pi and nRF52840 evidence is not required to approve this
contract. It is required later for implemented/conformance transitions of the
assembled configurations.

## Acceptance Criteria

- [ ] **RP-001:** Both runtime targets compile against the same portable root and focused
  contract owners without importing each other or a concrete backend.
- [ ] **RP-002:** One successful storage audit accounts for every correctness-relevant
  profile store with checked exact totals, including a render workspace whose
  four structural capacities equal the configured `renderWorkspace` limits
  and candidate/published semantic stores whose structural capacities equal
  `maximumSemanticStructuralOccurrences`.
- [ ] **RP-003:** Invalid, missing, undersized, overflowing, incompatible
  configurations and invalid static callable tables fail before client code or
  endpoint use.
- [ ] **RP-004:** Both profiles execute the stage order, bind state before body,
  release Canvas callable/capture before publication, and perform the exact
  cleanup row for every injected failure.
- [ ] **RP-005:** Shared fixtures produce value-for-value equal semantic,
  layout, drawing, render, interaction, publication, focused-failure, and
  disposition transcripts without comparing pointers or private bytes.
- [ ] **RP-006:** Exact-limit succeeds and first-excess fails deterministically for every
  storage family.
- [ ] **RP-007:** Failed derivation never replays admitted effects and releases all
  candidate/attempt storage. Admitted-work failures distinguish no applied
  work from partial application; partial application remains dirty with a
  paced semantic wake, subject to mandatory containment and quiescence.
- [ ] **RP-008:** Accepted handoff alone commits presentation-coupled routing; every other
  result preserves the previous committed set.
- [ ] **RP-009:** Refusal recovery retains only constant-space presentation intent.
- [ ] **RP-010:** Static generation rejects unsupported captures, stages only
  complete nonzero IDs/inline records, invokes one complete table, destroys
  each record, allocates zero heap bytes, and links no forbidden facility.
- [ ] **RP-011:** Dynamic conveniences remain outside `GiftUI` and do not alter portable
  fixture results.
- [ ] **RP-012:** Dependency, typed-source negative, borrow-poisoning, and
  generated-table coverage tests pass.
- [ ] **RP-013:** Resource and timing evidence is reproducible under the pinned MVP
  toolchains.
- [ ] **RP-014:** Initial materialization and replacement bind Interaction to
  SPEC-010's exact publishable candidate generation before publication; discard
  retires candidate-only generations and preserves committed state.
- [ ] **RP-015:** Every focused owner error returns through SPEC-009's generic
  carrier with exact value/context, mapping, cleanup, and equal cross-profile
  transcript. Application-owned rejection cases survive the same path without
  fabrication or diagnostics, including after partial mutation, within the
  unchanged 2-byte framework / 4-byte composed owner / 8-byte failure /
  72-byte cycle-result ceilings.

## Implementation Notes

The existing dynamic and bounded-static proof-of-concept stores may inform
migration, but conformance should be implemented through focused owner
protocols rather than by preserving legacy graph types. A fixture driver that
records one compact tagged event stream is preferred over profile-specific
assertions.

## Open Issues

The maintainer explicitly approved the 2026-10-02 shared-pipeline amendment
and matching SPEC-015 opportunity amendment. The approval gate is resolved;
the reproduced mutation-stage loss and inability to preserve application
rejections still block SPEC-001 T10.5/T10.6 until SPEC-013 Milestone 9 repairs
and validates the seam. Implementation and conformance are not established
by approval. No new architecture decision is proposed:
ADR-011 requires at-most-once mutation and dirty rederivation; ADR-014/015
require exact bounded failures, containment, and owner mapping; SPEC-009
already permits the finite generic owner-failure sum. The coordinated
SPEC-009, SPEC-010, and SPEC-011 amendments remain approved, and the focused
render-workspace schema change was explicitly reapproved on 2026-09-12. Its
production values remain owned by Wave 7 HOST-CONFIGURATION.

## Deferred and Follow-up Work

[FW-029](../future-work/fw-029-reduce-source-conditional-compilation.md)
captures the maintainer's conditional-compilation cleanup question. Revisit
when focused cleanup is requested, after current production joins, or when
build-selection work makes a mechanical removal practical. It adds no
requirement or implementation commitment to this contract. Retained rendering,
fine-grained observable tracking, replayable delivery, and additional runtime
profiles remain in their existing lifecycle or deferred tracks.

## References

- [P08 scoped storage ownership design](../implementation-designs/spec-015-p08-scoped-storage-ownership.md)
  is the non-authoritative SO-02 realization note for independent review.
  Implementation/fit and all SO criteria remain unproved.

- [Bounded RFC-014 implementation sequence](../iterations/iteration-003-review/rfc-014-implementation-plan.md).

- [2026-10-02 Shared Pipeline Amendment Review](../../Tests/ContractFixtures/SPEC013/Evidence/milestone-9/seam-amendment-review.md)
- [SPEC-013 Implementation Plan](../implementation-plans/spec-013-implementation-plan.md)
- [SPEC-013 Conformance Report](../conformance/spec-013-conformance.md)
- [Common Coordinator and Cleanup Implementation Design](../implementation-designs/spec-013-common-coordinator-and-cleanup.md)
- [Storage Audit and Overlay Ownership Implementation Design](../implementation-designs/spec-013-storage-audit-and-overlay-ownership.md)
- [Static Generation and Capture Lifetime Implementation Design](../implementation-designs/spec-013-static-generation-and-capture-lifetime.md)
- [Qualified Static Drawing Storage Implementation Design](../implementation-designs/spec-013-qualified-drawing-storage.md)
- [GiftUI MVP Specification Portfolio](../roadmap/MVP_SPECIFICATION_PORTFOLIO.md)
- [GiftUI MVP Scope](../iterations/iteration-001-mvp.md)
- [PROPOSAL-003](../proposals/proposal-003-giftui-mvp-architecture-establishment.md)
- [PROPOSAL-005](../proposals/proposal-005-observable-reference-state.md)
- [PROPOSAL-006](../proposals/proposal-006-canvas-path-stroke-drawing.md)
- [RFC-002](../rfcs/rfc-002-giftui-mvp-layered-architecture.md)
- [RFC-004](../rfcs/rfc-004-run-cycle-and-frame-transaction.md)
- [RFC-005](../rfcs/rfc-005-failure-diagnostics-propagation.md)
- [RFC-008](../rfcs/rfc-008-observable-reference-state-architecture.md)
- [RFC-009](../rfcs/rfc-009-canvas-path-stroke-drawing-architecture.md)
- [RFC-010](../rfcs/rfc-010-layout-semantic-core-adapter-boundary.md)
- [RFC-011](../rfcs/rfc-011-bounded-application-actions.md)
- [ADR index](../adrs/README.md)
- [SPEC-001](spec-001-signal-analyzer-reference-application.md)
- [SPEC-002](spec-002-portable-foundation.md)
- [SPEC-003](spec-003-failure-outcomes-and-containment.md)
- [SPEC-004](spec-004-capability-contribution-and-resolution.md)
- [SPEC-005](spec-005-text-resources.md)
- [SPEC-006](spec-006-declarative-view-semantics.md)
- [SPEC-007](spec-007-layout.md)
- [SPEC-008](spec-008-rendering.md)
- [SPEC-009](spec-009-execution-cycle-and-frame-handoff.md)
- [SPEC-010](spec-010-observable-reference-state.md)
- [SPEC-011](spec-011-interaction.md)
- [SPEC-012](spec-012-canvas-path-stroke-drawing.md)
- [SPEC-014](spec-014-backend-integration.md) — downstream sibling contract
- [SPIKE-003](../spikes/spike-003-portable-observable-reference-state-feasibility.md)
- [SPIKE-004](../spikes/spike-004-canvas-path-plan-feasibility.md)
- [SPIKE-007](../spikes/spike-007-static-action-storage-feasibility.md)
- [SPIKE-008](../spikes/spike-008-spec-012-exact-canvas-declarations.md)

### Amendment execution — 2026-10-02

Authorized owner repair began under SPEC-013 T9.1 after implementation-readiness
assessment. The amended contract is now implementing; approval records above
remain historical and do not establish conformance.

## Approved capture-resource consumer amendment — 2026-10-05

[Explicit retention approval](../iterations/iteration-002-cleanup/retention-approval.md)
and accepted [ADR-034](../adrs/adr-034-five-second-transition-capture.md) revise
SPEC-001's application capture bound to 404 entries and five seconds inclusive.
All three nRF live/model/admission regions MUST total `3 × 404 × 16 = 19,392`
bytes, 96,000 below the previous composition. Fixed record ABI/alignment,
profile ownership, no-heap policy, borrowed slot lifetime, reserved admission,
all unrelated workloads/regions and stack reservations remain unchanged.
The host workload remains 30s/80 delivered events/s and 2,404 accepted facts;
retained count is separately checked against the actual schedule (404 for the
synchronized inclusive-boundary corpus). Resource/profile reports MUST identify
new contracts and actual compiler/SDK/artifact identities. Historical 30s-contract
reports remain immutable. No timing/physical-coverage exception is enlarged.
Application-owned implementation and four-profile validation are derived in
SPEC-001 milestone 12; this consumer amendment adds no reusable host algorithm
or runtime-profile policy. Current status retains the prior implemented owner
baseline; this amendment's implementation/conformance is tracked separately.
