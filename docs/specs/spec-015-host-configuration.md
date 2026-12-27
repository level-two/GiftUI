---
id: SPEC-015
feature: giftui-mvp-architecture
title: MVP Target-Host Configuration Contract
status: implementing
authors:
  - codex
created: 2026-08-28
updated: 2026-11-09
proposal:
  - PROPOSAL-002
  - PROPOSAL-003
  - PROPOSAL-004
  - PROPOSAL-005
  - PROPOSAL-006
  - PROPOSAL-007
related_rfcs:
  - RFC-015
  - RFC-012
  - RFC-001
  - RFC-002
  - RFC-003
  - RFC-004
  - RFC-005
  - RFC-006
  - RFC-008
  - RFC-009
  - RFC-011
  - RFC-014
related_adrs:
  - ADR-041
  - ADR-040
  - ADR-039
  - ADR-038
  - ADR-001
  - ADR-034
  - ADR-004
  - ADR-006
  - ADR-007
  - ADR-008
  - ADR-012
  - ADR-015
  - ADR-016
  - ADR-017
  - ADR-018
  - ADR-019
  - ADR-020
  - ADR-023
  - ADR-026
  - ADR-027
  - ADR-031
  - ADR-033
  - ADR-035
  - ADR-036
  - ADR-037
related_specs:
  - SPEC-001
  - SPEC-003
  - SPEC-004
  - SPEC-005
  - SPEC-008
  - SPEC-009
  - SPEC-010
  - SPEC-011
  - SPEC-012
  - SPEC-013
  - SPEC-014
related_future_work:
  - FW-038
  - FW-009
  - FW-043
  - FW-035
  - FW-022
  - FW-030
  - FW-032
  - FW-033
related_explorations: []
related_spikes: []
supersedes: []
superseded_by: []
target_milestone: MVP
---

# SPEC-015: MVP Target-Host Configuration Contract

> [I4–I5 Static transition](../reviews/rfc-013/q06/static-runtime.md) ·
> Target and evidence changes await owner review. This contract remains in force.

> **Option B amendment approved — 2026-10-12.** Under accepted
> [ADR-038](../adrs/adr-038-construction-graph-and-operational-contracts.md), graph
> records describe exact direct construction dependencies; operational and lifetime
> obligations are audited separately. [Approval and documentation-only limit](../iterations/iteration-003-review/rfc-014-spec-approval.md#option-b-construction-graph-amendment--2026-10-12).
> Option B implementation is a separate activity and has not started. P08 remains incomplete.

> **Scoped host correction approved — 2026-10-11.** Eugene replied “Approved, please proceed” after separate review of the exact P08 proposal. [Approval record](../iterations/iteration-003-review/rfc-014-spec-approval.md#scoped-host-lifetime-amendment--2026-10-11). The host permits `~Escapable` conformers with compiler-checked dependence on supplied backing; existing construction, activation and teardown duties remain. Implementation/evidence are still required.

> **RFC-014 amendment approved — 2026-10-10.** Eugene explicitly approved the
> coordinated amendments presented in `9b2ff666` and requested a precisely scoped
> implementation plan. [Approval record](../iterations/iteration-003-review/rfc-014-spec-approval.md).
> The amendment section controls conflicts with the retained baseline realization.
> Earlier completed evidence applies to `53740a73`, not to this new implementation.

> **macOS deployment minimum approved — 2026-11-09.** Eugene directed: “Move
> the package minimum to macOS 26 and align the governing docs and checks.” The
> package minimum is macOS 26.0 for both macOS profiles. macOS 15 deployment
> support is dropped; Raspberry Pi ARMv6 and nRF52840 targets are unchanged.
> This platform-minimum decision does not change the approved Swift 6.4 project-
> local compiler baseline or close any P08/P10/iteration gate.

**Current disposition — 2026-10-03:** The maintainer explicitly directed
performance work to future iterations and closure of the remaining Specifications.
[Recorded authorization](../../Tests/ContractFixtures/SPEC001/Evidence/milestone-10/iteration-closeout-20261003/remaining-spec-transition-approval.md) closes SPEC-001, SPEC-011, and SPEC-015
as `implemented` with approved exceptions for measured timing failures and
missing connected evidence. The original requirements and raw results are retained.
FW-027/FW-032 track performance; FW-031/FW-033 track connected validation.
Earlier open-gate statements below describe the pre-approval history.

> **Amendment approved — 2026-10-02:** The maintainer explicitly accepted
> this amendment together with SPEC-013: `HostOpportunityResult` preserves
> the configured cycle owner-failure type through the host boundary. This
> revision is `approved` and authoritative; implementation of the amendment
> has not begun. The pre-amendment baseline is preserved at Git revision
> `a7202dc5`. Host resource ceilings and policy mappings remain unchanged.

> **Approval status:** Explicitly reapproved by the maintainer on 2026-09-12.
> The approved workload-schema amendment supplies SPEC-008 render-workspace
> limits through approved SPEC-013. This amended contract is authoritative for
> implementation. SPEC-001 remains independently approved, and neither
> Specification redefines the other's ownership.
>
> On 2026-09-13, the maintainer explicitly approved correcting every
> compiler-invalid `borrowing var` protocol requirement below to an ordinary
> read-only property requirement. This is a spelling correction only: it
> preserves immutable borrowed-use semantics and matches the accepted
> SPEC-013 and SPEC-014 protocol-property form.
>
> Implementation began on 2026-09-13 through the approved implementation
> plan. This transition does not change the contract or imply conformance.
>
> On 2026-09-20, the maintainer explicitly approved and reapproved the
> SPEC-013/SPEC-015 semantic-capacity correction after production traversal of
> the fixed SPEC-001 hierarchy. Schema 3 records semantic structural
> occurrences separately from semantic nodes and uses the measured maximum
> complete hierarchy: 48 semantic nodes, 14 body evaluations, 5 modifier
> applications, 6 actions, depth 26, and 81 retained structural identities.
> The amendment is authoritative and implementation remains in progress.
>
> On 2026-09-20, the maintainer explicitly approved the follow-on measured
> layout-capacity amendment. The production join requires 53 layout scopes,
> with revised exact Dynamic and Static layout/render-workspace projections
> and checked profile totals. This amendment is authoritative and does not
> claim implementation conformance.
>
> **2026-09-27 approved target amendment:** The maintainer explicitly approved
> the `KMRTM24024-SPI` portrait 240 x 320 direct-SPI nRF preset in place of the
> former 480 x 320 fixture, coordinated with SPEC-001, SPEC-004, and SPEC-014.
> Earlier generated manifests and evidence still describe the old fixture.
>
> **2026-09-27 approved landscape correction:** The maintainer requested a
> horizontal nRF image after the connected portrait image appeared mirrored.
> The authoritative preset below uses 320 x 240, a 320 x 4 RGB565 region,
> 640-byte rows, and 2,560-byte raster/payload/in-flight bounds.
>
> On 2026-09-20, the maintainer explicitly approved the completed production
> hierarchy measurement. Every preset now requires semantic depth 34, 48
> semantic nodes, 14 body evaluations, 50 modifier applications, 6 actions,
> 126 retained semantic identities, 98 coherent render/layout scopes, and
> render/layout depth 13. The resulting profile totals are 41,376 Dynamic
> bytes and 36,368 Static bytes. The release glyph and drawing ceilings remain
> unchanged.
>
> On 2026-09-23, the maintainer authorized the T6.8 Static admission-storage
> amendment. Each Static admission and sealed region grows from 2,176 to
> 3,840 bytes for 32 full 112-byte typed compact facts and 256 bytes of
> metadata and reserved fact storage. The Static profile total is 39,696
> bytes. Dynamic profile sizes and the shared fact capacities are unchanged.
>
> On 2026-09-21, the maintainer approved a diagnostic-capacity amendment.
> A full 96-byte ASCII `SignalAnalyzerDiagnostic` produces 214 text scalars
> and positioned glyphs in the shared hierarchy. Every preset now reserves
> 224 scalar/glyph slots (the measured maximum plus ten), consistently across
> layout, render, render sink, and generated workload metadata. A follow-up
> full-pipeline measurement found 27 lines for 96 `W` bytes and 117 lines for
> 96 LF bytes, both valid exact diagnostics. The shared layout/render-workspace
> line ceiling is therefore 128. The 98-scope and scope-derived named
> profile-store projections do not change;
> concrete target implementations must still prove their actual transient
> storage and stack costs under the larger glyph workload.
>
> On 2026-09-23, the maintainer explicitly approved the coordinated render
> operation-capacity amendment. Every preset reserves 145 ordinary and 150
> combined render/sink operation slots. These are finite release ceilings,
> not the 30 ordinary/35 combined operation observation from the short
> diagnostic fixture. The fixed hierarchy has at most 12 background scopes,
> 128 admitted text lines, and five Canvas strokes, so 145 combined operations
> is the structural upper bound; the release ceiling adds five slots. The
> same limits apply to all four presets without changing the profile-store
> byte projections or the rendering counting rules.

## RFC-014 runtime amendment

Amendment map and review: [RFC-014 specification review](../iterations/iteration-003-review/rfc-014-spec-amendment-review.md).

**Approved contract under ADR-035/036/037.** This section replaces the schema-3
expanded-hierarchy production input and root-reference access realization. The
existing host roles (with ADR-038 construction-edge semantics below), activation,
failure policy, extents, queues, pacing, capabilities, transports and application
service ownership remain. Scalar workload
bounds may be generated; occurrence topology may not. No external-package API
or new host abstraction is authorized (RFC-013 / ITERATION-004 owns that work).

### Schema-4 runtime workload and validation

`SignalAnalyzerHostWorkload.schemaVersion` becomes exactly **4**. Its required
RuntimeProfileLimits includes every SPEC-013 records/models field. Add these
UInt32 workload fields: `requiredPathEntries`, `requiredPayloadBytesPerBank`,
`requiredInteractionIdentityComponents`; add UInt16 `requiredPathDepth`,
`requiredPathChildFanout`, `requiredIdentityComponentsPerKey`. Their non-narrowed
values must fit the corresponding limits; checked conversion failure is rejected.
Existing schema-3/older inputs are rejected by validation before activation; no
runtime defaulting silently fills the new fields.

The checked-in workload descriptor specifies scalar capacities and supported
source/type vocabulary, not expanded occurrences, parent/child tables or active
branches. It may derive conservative path/payload bounds from that finite
vocabulary. Before approving production adoption, actual runtime traversal over
the full supported workload must prove those bounds, including every conditional
shape and diagnostics. An incorrect descriptor fails implementation conformance;
it is never substituted for runtime topology. Type-role/codecs, schema witnesses
and fonts remain permitted generated inputs. Both source and build dependency
scans must prove removal of generated expanded graph consumers at migration.

Preserve analyzer logical limits: 48 semantic nodes, 126 structural occurrences,
14 bodies, 50 modifiers, six actions, depth 34; 98 layout/render scopes at depth
13; 224 text/glyph slots, 128 text-line slots; existing five-Canvas drawing and
145 ordinary/150 combined operation bounds. The runtime record implementation
must not enlarge these to fit. The new independent path/payload/identity capacities
must be declared in each immutable workload and covered by actual supplied pools;
they are not fabricated from the historical 24/32-byte record assumptions.

For analyzer, RuntimeModelLimits selects two metadata slots, four owning tickets,
two frame pins and one model-capture bank. Owning-ticket capacity includes live
application/candidate tickets; registration references and frame pins are separate.
For the finite counter composition use two scalar-model slots, four owning tickets,
two frame pins and zero capture banks. Only one active root registration is required
by either selected application; metadata/ticket capacity does not add locations
or guarantee replacement. Independent conformance fixtures may configure other
finite limits but cannot be presented as the production preset.

Every profile validates exact equality of RuntimeProfileLimits with its workload
requirements, complete storage and audit fields, finite Canvas witness coverage,
model schema compatibility and three-bank ownership. Changed record/descriptor
layouts invalidate the audit and require regeneration/revalidation. Structural
stage checks precede workload sufficiency, then existing capability/backend and
service validation in the existing order. Missing model/pool storage maps through
SPEC-013 missingStorage/insufficientStorage; mismatched schema/limits use existing
host workload mismatch/insufficientWorkloadCapacity routes. No client code or
service runs during validation. The first error remains primary during cleanup.

Schema-4 retains scalar descriptor values as compile-time inputs, but validation
MUST NOT require a generated graph or execute a body to discover whether startup
is safe. Finite descriptor bounds authorize supplied storage; runtime first-excess
checks still contain an unexpected candidate. Full-source/workload conformance
proves that all supported production paths fit those supplied capacities.

### Owners, resource ledger and migration

The host/profile bridge owns stable storage and the scoped read/write witnesses;
Presentation sees only its schema. Host caches that independently retain a model
must own accounted tickets, not a root alias. Replacement explicitly transfers
the installed final ticket or refuses under SPEC-010. A callback must not acquire
an independent owner or read inside a guarded replacement reservation. Host-owned checked owner-instance issuance survives replacement assemblies and
is included in the host ledger. Frame pins and registration lifetimes prevent
backing reuse; callbacks after shutdown cannot
resolve stale generations. Stop/drain producers and IRQ handoffs before releasing
model backing, including partial initialization and failed activation.

A schema-4 audit replaces historical schema-3 byte projections for the migration,
not applicable physical ceilings. Report a complete per-application/per-target
ledger: application/source/admission/model, profile, layout/render/Canvas, text,
capability, backend payload/in-flight regions, host/service/owner control, static
initialization and feasible stack/IRQ overlap. Each allocation has one owner,
count, stride/alignment, lifetime and actual linked section or stack path. Static
must fit target RAM/flash with zero heap; Dynamic reports bounded heap plus
allocator overhead. No provisional control allowance or fixture subtotal is a
budget, no missing path is zero, and no source/admission storage is loaned out.

The 2026-10-16 [human-approved counter exception](../iterations/iteration-003-review/p08-counter-resource-acceptance.md),
recorded in [ADR-040](../adrs/adr-040-counter-physical-sram-budget.md), permits only
the finite P08 nRF52840 Embedded Static counter image up to **262,144 total SRAM
bytes**. Normal analyzer/default RAM remains **196,608**, with its existing
**27,648** main stack. Counter main/ISR reservations MUST cover complete feasible
software/callback/recursion/startup and exception/FPU paths, with all guards,
alignment and other linked storage charged once; their selection is implementation
configuration, not a lower-bound waiver. Actual new ELF charge AND address extent
MUST fit physical SRAM, and its address-specific stack/allocator proof MUST be
requalified. Existing capability/capture/raster/payload/heap/flash/workload and
identity/corpus limits remain unchanged. This approved resource amendment neither
closes P08/SO nor extends historical image evidence to a new configuration.


Retain ADR-034's three 6,464-byte transition regions (19,392 total), the existing
nRF raster/payload/in-flight limit and all board/toolchain/ABI constraints.
Pin/check SPEC-013's compiler configuration for the migration. Retain 250,000 µs
frame pace and admitted-fact service bound, production burst/queue limits and
retry counting. The known 4 MHz transfer issue remains unmet separately; smaller
records do not prove timing. Connected Pi/nRF validation requires its existing
explicit authorization and cannot be inferred from a cross-build.

The counter is the existing finite root/typed-actions/changing-text/disabled-Button/
optional-stroke corpus. Its own immutable scalar workload descriptor and actual
storage ledger use the same schema-4 contracts without analyzer storage or external
package claims. Source-route completeness and behavior must match that corpus;
this amendment adds no counter feature or new production platform.

Retain the old production route until approved Spec amendments, a ready plan and
migration acceptance authorize replacement. Then remove expanded graph production
inputs while retaining independent recording/oracle controls. Do not reclassify
existing baseline evidence as schema-4 conformance. Physical limit changes require
a reviewed Spec amendment; architectural bound changes return to the maintainer.

### RFC-015 scoped storage ownership — approved 2026-10-13

Under [accepted ADR-039](../adrs/adr-039-scoped-storage-ownership.md), the
[exact amendment packet](../iterations/iteration-003-review/rfc-015-spec-amendments.md)
is approved and applied here verbatim. [Approval provenance](../iterations/iteration-003-review/rfc-015-contract-acceptance.md)
retains the explicit maintainer instruction. The following additional criteria
remain unmet; the Specification remains implementing.

### S15.1 Construction, transfers and retirement

CounterGeometry and CounterCandidateBacking/CounterCommittedBacking/CounterHitBacking
MUST explicitly admit ~Copyable and ~Escapable Self, retaining all existing owned
measurement/operation results. Concrete P08GeometryAccess/P08CandidateAccess/
P08CommittedAccess/P08HitAccess MUST be fileprivate, ~Copyable and ~Escapable with
private fields/constructors and SemanticCompleteIdentity for each bank's Identity.
P08StorageSession holds private geometry and scoped keys; its consuming constructor
has `@_lifetime(copy geometry, copy interaction)`. No capability accessor is exposed.

Supplied storage and pipeline, both profiles, and CounterRetiredStorage use this
complete generic constraint set, preserving their existing concrete scope types:

```swift
where G: CounterGeometry & ~Copyable & ~Escapable,
      C: CounterCandidateBacking & ~Copyable & ~Escapable,
      R: CounterCommittedBacking & ~Copyable & ~Escapable,
      H: CounterHitBacking & ~Copyable & ~Escapable,
      C.Identity == SemanticCompleteIdentity, R.Identity == SemanticCompleteIdentity,
      H.Identity == SemanticCompleteIdentity
```

Their base declarations are ~Copyable, ~Escapable; pipeline retains
RuntimeCompletePipelineOwner. Supplied/pipeline geometry and Interaction fields
become private. Consuming storage-transfer initializers MUST add
`copy geometry, copy interaction` to their existing `copy models, copy root,
copy semantic, copy values, copy scopedControl` union. The trusted raw-control route
instead preserves `borrow control` and adds the same two dependencies. Supplied
retains audit; pipeline retains owned limits/endpointConfiguration. Session.intoSupplied
consumes model/root/semantic/values/control and has `@_lifetime(copy self, copy models,
copy root, copy semantic, copy values, copy control)` with its existing owned audit.
No mandatory backing/origin is omitted from ADR-038's construction graph.

CounterRetiredStorage privately holds semantic, geometry and Interaction;
its consuming initializer has `@_lifetime(copy semantic, copy geometry, copy interaction)`.
Its `mutating resetAfterQuiescence()` retains `@_lifetime(self: copy self)`.
Supplied's consuming `retireInertStorage()` and pipeline's consuming
`retireQuiescedStorage()` each return that scoped carrier with `@_lifetime(copy self)`.
Inert retirement requires no transfer to coordinator; active retirement requires
stop/drain/quiescence and release of pins/registrations, including the cache ticket
at its existing pre-quiescence point, then consumption of takeQuiescedOpportunity's
Optional and its pipeline exactly once. Model/root/value/control cleanup still completes.

Live host/state preserve consuming supplied plus activationSpan initialization with
`@_lifetime(copy supplied, copy activationSpan)`. State has inert(supplied, span),
active(coordinator, optional model ticket, span), retired(retired storage, span) cases;
every activation/opportunity/retirement rewrite retains `@_lifetime(self: copy self)`.
Retired accesses stay scoped through the activation callback even after teardown.
Reset retains semantic reset, geometry reset then Interaction resetAllStorage order.
Static and Dynamic retirement transfer equivalently; borrowing fields from a dying
carrier, copying private fields or dropping an input dependence is forbidden.

CounterReturnedWorkspaces declaration/initializer explicitly require all G/C/R/H
Copyable & Escapable in addition to existing protocol/equality constraints.
Pipeline.returnWorkspaces(checks:) is available only in an extension with those
same owned constraints. Scoped routes return owned report/check counts, never workspaces.
Optional/enum/tuple/generic/closure wrappers MUST retain the union or reject access;
no Any/existential/collection/escaping closure/task/async transfer may erase it.

Replace the old initialized CounterStaticKeys? slot, its binding/init/take/control/
audit/deinit sites together. Five typed banks and final geometry objects have disjoint
validated regions and one physical inventory; the old owner cannot coexist over those
bytes. The historical 2,412 bytes is no replacement layout promise. Physical design
must specify actual offsets/fit/realization before source work; this amendment adopts
no raw offsets and claims neither syntax acceptance nor optimization.

### S15.2 Additional acceptance criteria

- [ ] **HC-SO-001:** Four-profile actual supplied→pipeline→coordinator→host→retirement
  chains accept moves and owned reports; paired negatives reject copy/use-after-consume,
  escape beyond each owner independently, activation-span escape, direct/generic Optional/
  tuple/closure erasure, owned-only workspace return, construction/extraction, escaping/
  Sendable/task transfer and overlapping access for the intended classified cause.
- [ ] **HC-SO-002:** Exact old/new slot, binding, initializer, control, audit and destructor
  inventory plus fault-at-step/early-return/repeat-session transcripts establish S13/S15
  lifetime and backing-last duties for both profiles. Host validation remains before
  activation, preserves first error and rejects mismatched provenance/capacity without
  client/service effects. Independent action/semantic/pixel controls remain unchanged.
- [ ] **HC-SO-003:** Complete current-source caller/route inventory, four registered
  counter routes and early linked Pi/nRF artifacts include ABI, allocator and feasible
  nested-stack/RAM/flash evidence. A smaller source value or passing link cannot close
  HC-RD-003; the prior 58,648-byte frame/27,648-byte ceiling remains failed until replaced
  by measured passing evidence. P08/R07/T8.1 acceptance requires independent exit review;
  P09–P12, hardware and existing unmet timing dispositions remain separate.

### Amendment acceptance criteria

- [ ] **HC-RD-001:** All four analyzer manifests and finite counter compositions
  use schema 4 with explicit records/models bounds and exact validated audits;
  missing/mismatched fields, schema 3, missing witness and each first-excess case
  fail before activation without topology-generation dependency or fallback.
- [ ] **HC-RD-002:** Actual host caches/tickets, service callbacks, guarded replacement,
  frame reads, partial construction, activation and teardown prove backing lifetime
  and no stale key/action dispatch. Both profiles agree under equal limits.
- [ ] **HC-RD-003:** Complete linked ledger, actual source-route inventory, runtime
  branch coverage, zero-heap/stack/ABI checks and independent semantic/action/pixel
  oracles establish both applications' migration under unchanged logical/physical
  constraints. Cross-builds and the prior hand-written bridge are not substitutes.
- [ ] **HC-RD-004:** Existing pacing/admission/queue/workload and connected-validation
  criteria retain their actual dispositions. The migration report names artifacts,
  limits, unsupported forms and any unmet gate without reopening investigation.

## Summary

This Specification defines the one immutable composition root that joins a
GiftUI runtime profile, capability resolution, exact text resources, a raster
backend endpoint, normalized input, wake and pacing integration, the Signal
Analyzer fact and action domains, root observable-model access, and total
failure policy into each of the four MVP target hosts.

It freezes deterministic startup order, structural graph validation, the
independent conjunctive Canvas-capacity and `rasterPresentation` gates,
immutable action/model binding, bounded pacing, operational-health handling,
teardown, and hardware-free conformance fixtures. It does not move platform
mechanics into portable Presentation or claim connected-hardware conformance.

## Scope

### Supported macOS deployment minimum

The macOS Dynamic and Static package configurations require macOS 26.0 or later.
The package declaration and maintained macOS compiler-check targets MUST use
the same 26.0 minimum; the host SDK/check environment requires Xcode 26 or later.
No macOS 15 compatibility implementation is required.
Raspberry Pi ARMv6 and nRF52840 targets do not inherit this desktop minimum.

This Specification covers:

- target-host configuration for macOS dynamic, macOS static, Raspberry Pi 1 /
  Linux dynamic, and nRF52840 static;
- exact component-role cardinality and dependency direction;
- immutable configuration values and startup validation reports;
- runtime-profile storage audit consumption;
- exact text-resource, endpoint, surface, capability, and workload joins;
- one Signal Analyzer action domain, handler, root model target, and fact
  admission domain;
- one normalized input source family and one runtime wake integration;
- finite frame pacing and retryable-refusal policy;
- total residual failure policy and optional diagnostic projection;
- quiescence, observation shutdown, and complete graph reconstruction; and
- hardware-free four-preset fixtures plus later connected-target evidence.

MVP inclusion is required to assemble the same portable Signal Analyzer
presentation across the four validation configurations in `docs/iterations/iteration-001-mvp.md`.
Without this contract, approved reusable modules cannot establish that their
limits, lifetimes, resources, actions, capabilities, and policies describe one
coherent executable stack.

## Goals

- Make every cross-owner startup invariant explicit and fail closed before the
  first run cycle.
- Preserve one portable Presentation and equivalent observable transcripts
  across both runtime profiles and all four target hosts.
- Keep platform, backend, driver, transport, clock, scheduler, and hardware
  identity at the composition boundary.
- Provide finite production configuration and policy inputs with reproducible
  evidence.
- Permit an implementation planner to construct the four hosts without
  inventing ownership, startup order, or recovery behavior.

## Non-goals

- Adding public `GiftUI` declarations or target-selection branches to portable
  Presentation.
- Redefining focused contracts owned by SPEC-003 through SPEC-014.
- Creating a service locator, dependency-injection framework, open capability
  registry, ambient platform lookup, or platform-owned vertical stack.
- Live mutation of the component graph, surface extent, capability snapshot,
  runtime profile, action domain, or production capacities.
- Selecting concrete macOS window-system APIs, Linux device paths, PiScreen
  transports, nRF52840 peripherals, GPIO acquisition, or board pin mappings.
- Treating diagnostic delivery as semantic control.
- Claiming Raspberry Pi or nRF52840 connected-hardware conformance from host,
  simulator, compile, link, or recording fixtures.

## Dependencies

SPEC-004, SPEC-012, SPEC-013, and SPEC-014 are the direct Wave 7 prerequisites
and are approved. SPEC-003, SPEC-005, and SPEC-009 through SPEC-011 supply the
failure, resource, execution, observable, and interaction values joined here.
All ADRs listed in metadata are accepted. ADR-002 and ADR-013 are superseded
and are not authority.

SPEC-001 is the approved downstream application integration contract. Its fixed
four-channel workload, six-action domain, 250-millisecond cadence, fact-storage
shape and 240 x 240 Pi fixture are authoritative application inputs. The
2026-09-27 amendments replace the 480 x 320 nRF fixture with the
`KMRTM24024-SPI` module, initially 240 x 320 portrait and subsequently
320 x 240 landscape.
SPEC-015 approval authorizes only the reusable host-assembly contract and the
four configuration obligations defined here;
SPEC-001 approval authorizes the application contract that consumes them.

## Related ADRs

- [ADR-039](../adrs/adr-039-scoped-storage-ownership.md) governs the additive
  scoped-storage ownership contract above, preserving the existing decisions.
- ADR-001 places the Signal Analyzer's Domain, Data, Presentation, and concrete
  target composition in their inward dependency order.
- ADR-034 supplies the four-channel, 10-Hz-per-channel, 80-transition-per-
  second workload bound used by the admission-service proof.
- ADR-004 supplies the fixed portable hierarchy, six controls, and
  250-millisecond presentation cadence used by the host workload manifest.
- ADR-006 requires profile-equivalent semantics below different storage and
  dispatch strategies.
- ADR-007 and ADR-008 place complete-stack knowledge in an acyclic target-host
  composition root while keeping `GiftUI` the sole portable import.
- ADR-012 requires latest-revision recovery intent, finite host pacing, and a
  terminal unavailable state.
- ADR-015 and ADR-016 require total residual policy after mandatory effects and
  make diagnostics optional and non-authoritative.
- ADR-017 through ADR-020 separate structural selection, immutable capability,
  policy, and health and require bounded host-side `rasterPresentation`
  resolution.
- ADR-023 requires the host to own one exact immutable compatible text-resource
  package for the runtime lifetime.
- ADR-026 requires bounded profile-equivalent observable storage below the
  portable source surface.
- ADR-027 requires a target-composed bounded Presentation-fact adapter between
  the application executor and GiftUI mutation domain.
- ADR-031 requires independent conjunctive Canvas structural-capacity and
  `rasterPresentation` startup gates.
- ADR-033 requires one immutable typed action domain and handler bound to the
  current root observable-model generation.

## Terminology

**Host preset**
: One immutable description of a supported profile, component graph, workload,
  resources, policies, and external integration contracts.

**Structural gate**
: Startup validation of graph shape, role cardinality, profile storage, and
  workload-to-capacity relations. It does not establish semantic capability.

**Capability gate**
: SPEC-004 resolution of all four `rasterPresentation` contributions into one
  immutable effective value. It does not establish Canvas producer capacity.

**Assembly report**
: The bounded immutable success transcript retained for one host lifetime or
  the first deterministic validation failure returned before construction.

**Application opportunity**
: Serialized entry on the Signal Analyzer application executor for source,
  repository, use-case, and admission-adapter work.

**Runtime opportunity**
: A serialized call to SPEC-013's `runOpportunity()` after a wake request and
  host pacing permit it. Wake callbacks never call it synchronously.

**Admission service window**
: The half-open interval beginning when the first compact fact becomes pending
  after the preceding seal and ending when the host begins the next runtime
  opportunity. It is bounded independently from the minimum frame interval.

**Workload manifest**
: The immutable, inspectable value that records every application-derived
  semantic, layout, render, Drawing, action, fact, and input count used to prove
  one preset's production limits before owner construction.

## Public Contract

This Specification adds no public API to `GiftUI`. Portable Presentation MUST
compile with only `import GiftUI` and MUST NOT name a host preset, runtime
profile, capability snapshot, backend, resource package, input adapter,
executor, scheduler, platform, driver, transport, or hardware target.

For equivalent normalized facts, actions, pointer events, resources, limits,
and endpoint scripts, all four host fixtures MUST produce equal semantic,
layout, render-operation, action-dispatch, failure, and publication
transcripts. Pixel encoding and physical delivery may differ only as permitted
by the selected approved backend contracts.

Changing any immutable preset field requires teardown and construction of a
new host. No portable client may observe or request live reconfiguration.

## Module Contract

`GiftUIHostConfiguration` owns the package SPI in this Specification, pure
validation, immutable assembly reports, the owner adapters that join focused
contracts, and common four-preset recording fixtures. It may import the
approved contract-owner modules required to compose them. It MUST NOT own
portable semantic, layout, render, drawing, capability, backend, observable,
interaction, or execution behavior.

Each executable target owns one composition root outside portable
Presentation. It may import `GiftUIHostConfiguration` and its selected concrete
runtime, resource, raster, surface, display, input, application-executor,
scheduler, driver, transport, OS/RTOS, HAL, and hardware integrations. No
selected component may import the executable or host preset.

`SignalAnalyzerDomain`, `SignalAnalyzerData`, and
`SignalAnalyzerPresentation` MUST NOT import `GiftUIHostConfiguration` or a
concrete host. `GiftUIRuntimeCore`, focused owners, capabilities, resource
owners, and backend owners preserve the import prohibitions in their approved
Specifications.

The host is the first and only owner allowed to join:

- profile storage with a concrete endpoint;
- focused-owner results with SPEC-003 failure policy;
- a candidate action record with the root model target generation;
- component-owned capability contributions with host resource policy;
- application callbacks with typed fact admission; and
- wake reasons with platform scheduling and pacing.

Under ADR-038 the host binds the existing typed consumer-owned wake contract to
platform scheduling once. Runtime-owned admission MAY notify automatically
through that binding; producers are not required to forward every accepted
result through host composition. This does not transfer execution or application
semantics to the host or change any approved module-import prohibition.

## Types / APIs

The following declarations are package SPI. Concrete static hosts MAY generate
specialized equivalents with the same values and behavior.

```swift
package enum MVPHostKind: UInt8, Equatable, Sendable {
    case macOSDynamic = 0
    case macOSStatic = 1
    case raspberryPiDynamic = 2
    case nrf52840Static = 3
}

package enum HostComponentRole: UInt8, Equatable, Sendable {
    case runtimeProfile = 0
    case textResourcePackage = 1
    case renderProducerContribution = 2
    case rasterBackendContribution = 3
    case surfaceDisplayContribution = 4
    case hostResourcePolicyContribution = 5
    case rasterEndpoint = 6
    case applicationExecutor = 7
    case signalSource = 8
    case signalRepository = 9
    case useCaseSet = 10
    case factAdmission = 11
    case actionDomain = 12
    case actionHandler = 13
    case rootModelTarget = 14
    case normalizedInput = 15
    case wakeRequester = 16
    case residualPolicy = 17
}

package struct HostComponentRoleSet: OptionSet, Equatable, Sendable {
    package let rawValue: UInt32
    package init(rawValue: UInt32)
    package init(_ role: HostComponentRole)
}

package struct HostComponentRecord: Equatable, Sendable {
    package let role: HostComponentRole
    package let dependencies: HostComponentRoleSet
}

package protocol HostComponentGraphView: ~Copyable {
    var count: UInt8 { get }
    borrowing func record(at index: UInt8) -> HostComponentRecord?
}

package struct HostPacingPolicy: Equatable, Sendable {
    package let minimumFrameIntervalMicroseconds: UInt32
    package let maximumFactServiceLatencyMicroseconds: UInt32
    package let minimumAcceptedTransitionSpacingMicroseconds: UInt32
    package let maximumTransitionFactsPerServiceWindow: UInt16
    package let maximumBootstrapFactsPerServiceWindow: UInt8
    package let maximumActionInducedFactsPerServiceWindow: UInt8
    package let maximumRetryableRefusals: UInt8
    package init?(minimumFrameIntervalMicroseconds: UInt32,
                  maximumFactServiceLatencyMicroseconds: UInt32,
                  minimumAcceptedTransitionSpacingMicroseconds: UInt32,
                  maximumTransitionFactsPerServiceWindow: UInt16,
                  maximumBootstrapFactsPerServiceWindow: UInt8,
                  maximumActionInducedFactsPerServiceWindow: UInt8,
                  maximumRetryableRefusals: UInt8)
}

package enum HostResidualPolicyContext: UInt8, Equatable, Sendable {
    case startupValidation = 0
    case activation = 1
    case presentationBackpressure = 2
    case presentationRetryableRefusal = 3
    case presentationUnavailable = 4
    case containedCandidateFailure = 5
    case staleInputOrRegistration = 6
    case backendOperationalFailure = 7
    case safetyNotProven = 8
}

package struct SignalAnalyzerHostCardinality: Equatable, Sendable {
    package let actionCaseCount: UInt16
    package let rootModelLocationCount: UInt16
    package let activeRegistrationCount: UInt16
    package let stagedAssociationCount: UInt16
    package let snapshotFactCapacity: UInt16
    package let compactFactCapacity: UInt16
    package let reservedFailureFactCapacity: UInt16
    package let normalizedInputSourceCapacity: UInt16
}

package struct SignalAnalyzerDrawingWorkload: Equatable, Sendable {
    package let canvasOccurrences: UInt16
    package let maximumLivePathPoints: UInt16
    package let maximumLivePathSubpaths: UInt16
    package let submittedStrokes: UInt16
    package let snapshottedPoints: UInt16
    package let snapshottedSubpaths: UInt16
    package let normalizedStrokeOperations: UInt16
    package let greatestLineWidth: GeometryScalar
    package let staticCallableCases: UInt16?
    package let maximumStaticCaptureBytes: UInt16?
}

package struct SignalAnalyzerHostWorkload: Equatable, Sendable {
    package let schemaVersion: UInt16
    package let requiredRuntimeLimits: RuntimeProfileLimits
    package let semanticNodeOccurrences: UInt16
    package let semanticStructuralOccurrences: UInt16
    package let renderSemanticScopeOccurrences: UInt16
    package let layoutScopeOccurrences: UInt16
    package let maximumRenderTraversalDepth: UInt16
    package let renderTextLineCount: UInt16
    package let positionedGlyphCount: UInt16
    package let ordinaryRenderOperations: UInt16
    package let inputEventsPerOpportunity: UInt16
    package let semanticActionsPerOpportunity: UInt16
    package let completionFactsPerOpportunity: UInt16
    package let drawing: SignalAnalyzerDrawingWorkload
}

package struct HostStructuralConfiguration: Equatable, Sendable {
    package let kind: MVPHostKind
    package let profile: RuntimeProfileKind
    package let runtimeLimits: RuntimeProfileLimits
    package let runtimeAudit: RuntimeStorageAudit
    package let cardinality: SignalAnalyzerHostCardinality
    package let workload: SignalAnalyzerHostWorkload
    package let pacing: HostPacingPolicy
}

package struct HostActionModelConfiguration: Equatable, Sendable {
    package let firstActionCode: UInt16
    package let lastActionCode: UInt16
    package let handlerCount: UInt8
    package let rootModelTargetCount: UInt8
    package let maximumNonTransitionPublicationsPerAction: UInt8
}

package struct HostInputWakeConfiguration: Equatable, Sendable {
    package let normalizedInputSourceCount: UInt16
    package let targetLocalPresentationGateCount: UInt8
    package let wakeRequesterCount: UInt8
    package let applicationAndMutationDomainsAreDistinct: Bool
    package let wakeRequesterIsNonReentrant: Bool
}

package struct HostEndpointConfiguration: Equatable, Sendable {
    package let effectivePresentation: EffectiveRasterPresentation
    package let descriptor: RasterSurfaceDescriptor
    package let payloadLimits: RasterPayloadLimits
    package let surfaceWritableCapacityBytes: UInt32
    package let displaySubmissionLifetime: SubmissionLifetime
    package let displayHandoff: SubmissionHandoff
    package let displayMaximumInFlightPayloads: UInt8
    package let displayMaximumInFlightBytes: UInt32
    package let textRasterRealization: RasterRealizationID
    package let healthOwnerCount: UInt8
    package let endpointAndDisplayShareHealthOwner: Bool
}

package protocol MVPHostResidualPolicyTable: ~Copyable {
    var fatalHookIsAvailable: Bool { get }
    borrowing func allowed(
        for context: HostResidualPolicyContext
    ) -> GiftUIAllowedDispositions
    borrowing func selection(
        for context: HostResidualPolicyContext
    ) -> GiftUIResidualDisposition
}

package enum HostValidationStage: UInt8, Equatable, Sendable {
    case graph = 0
    case runtimeProfile = 1
    case textResources = 2
    case workload = 3
    case capability = 4
    case endpoint = 5
    case actionAndModel = 6
    case inputAndWake = 7
    case policy = 8
}

package enum HostConfigurationError: Equatable, Sendable {
    case duplicateRole(HostComponentRole)
    case missingRole(HostComponentRole)
    case invalidGraph
    case profileMismatch
    case invalidRuntimeProfile(RuntimeProfileValidationError)
    case invalidTextResources(TextResourceValidationError)
    case invalidWorkload
    case insufficientWorkloadCapacity
    case capabilityUnavailable(RasterPresentationUnavailable)
    case invalidEndpointDescriptor
    case invalidActionDomain
    case invalidModelTarget
    case invalidInputIntegration
    case invalidWakeIntegration
    case invalidPacingPolicy
    case incompleteFailurePolicy
    case arithmeticOverflow
    case invariantViolation
}

package struct HostAssemblyReport: Equatable, Sendable {
    package let kind: MVPHostKind
    package let profile: RuntimeProfileKind
    package let storageAudit: RuntimeStorageAudit
    package let capabilitySnapshot: CapabilitySnapshot
    package let effectivePresentation: EffectiveRasterPresentation
    package let drawingPlanOperationLimit: UInt16
    package let minimumSinkOperationCapacity: UInt16
    package let cardinality: SignalAnalyzerHostCardinality
    package let minimumFrameIntervalMicroseconds: UInt32
    package let maximumFactServiceLatencyMicroseconds: UInt32
    package let minimumAcceptedTransitionSpacingMicroseconds: UInt32
    package let maximumCompactFactsPerServiceWindow: UInt16
    package let maximumRetryableRefusals: UInt8
}

package enum HostValidationResult: Equatable, Sendable {
    case valid(HostAssemblyReport)
    case invalid(stage: HostValidationStage, error: HostConfigurationError)
}

package enum MVPHostLifecycleState: UInt8, Equatable, Sendable {
    case valid = 0
    case activating = 1
    case active = 2
    case failed = 3
    case quiescing = 4
    case quiescent = 5
}

package enum HostActivationResult<Failure: Equatable & Sendable>:
    Equatable, Sendable
{
    case active
    case failure(Failure)
}

package enum HostOpportunityResult<OwnerFailure: Equatable & Sendable>:
    Equatable, Sendable {
    case cycle(RunCycleResult<OwnerFailure>)
    case invalidLifecycle
}

package protocol MVPHostInstance: ~Copyable, ~Escapable {
    associatedtype ActivationFailure: Equatable & Sendable
    associatedtype OwnerFailure: Equatable & Sendable = RuntimeOwnerFailure
    var lifecycleState: MVPHostLifecycleState { get }
    var assemblyReport: HostAssemblyReport { get }
    mutating func activate() -> HostActivationResult<ActivationFailure>
    mutating func runOpportunity() -> HostOpportunityResult<OwnerFailure>
    mutating func teardown()
}

package protocol MVPHostConfigurationValidator: ~Copyable {
    associatedtype ComponentGraph: HostComponentGraphView
    associatedtype ResidualPolicyTable: MVPHostResidualPolicyTable
    var structuralConfiguration: HostStructuralConfiguration { get }
    var componentGraph: ComponentGraph { get }
    var textResourceValidation: TextResourceValidationResult { get }
    var capabilityRequirement: RasterPresentationRequirement { get }
    var capabilityContributions: RasterPresentationContributions { get }
    var capabilityWorkspace: RasterPresentationResolverWorkspace { get set }
    var endpoint: HostEndpointConfiguration { get }
    var actionAndModel: HostActionModelConfiguration { get }
    var inputAndWake: HostInputWakeConfiguration { get }
    var residualPolicyTable: ResidualPolicyTable { get }
    mutating func validate() -> HostValidationResult
}

package protocol MVPHostResidualPolicy: GiftUIResidualFailurePolicy
where Context == HostResidualPolicyContext {}
```

A scope-bearing `MVPHostInstance` returned by a concrete construction function
MUST retain a compiler-checked lifetime dependence on its supplied backing or
consumed scoped coordinator. It MUST remain within every backing owner's
activation lifetime and MUST NOT escape an activation callback or survive backing
release. Validation MUST still precede live-owner construction and instance
exposure. The existing lifecycle methods remain the only activation, opportunity
and teardown entry points. Escapable conformers remain permitted; no new host
abstraction, role, policy or fallback is introduced by this constraint correction.

Each first-party preset exposes one concrete construction function with two
phases: it constructs its concrete validator from the exact inputs in the
following table, calls `validate()` once, and, only for `.valid(report)`,
constructs one concrete `MVPHostInstance` whose `assemblyReport` equals that
report. The function returns the first `HostValidationResult` on failure and
does not expose an instance. `ActivationFailure` is the preset's finite inline
sum of exact focused activation errors; it preserves the originating payload
until SPEC-003 mapping and contains no existential, reference, closure, string,
or diagnostic payload. A host instance is the only API that may activate,
enter `runOpportunity()`, or tear down the assembled owners.

Every role in `HostComponentRole` is required exactly once. A diagnostic
projector is optional, is not a component role, and cannot participate in
validation or correctness. `HostComponentRoleSet` uses bit
`1 << role.rawValue`; bits `18...31` are invalid. `HostComponentGraphView`
enumerates the exact compiler-visible **direct factory/construction dependency**
records of one preset under ADR-038. Production views return exactly eighteen
records, ordered by role raw value. Each dependency MUST name a lower role;
self-edges, unknown bits, dependencies prohibited by approved package/module
contracts and cycles are forbidden. A missing, duplicate, out-of-order,
truncated, cyclic, upward, or unknown record is a graph-stage failure before any
later accessor is evaluated.

The selected role-to-owner/factory inventory MUST identify every actual mandatory
construction input: borrowed or retained owners/values, backing, required bound
callbacks and the origins of derived configuration. Each input supplied by
another role MUST be represented as a direct construction edge to that role;
configuration derived from several roles MUST retain all its required origins.
An inert descriptor, wrapper, pointer or shared storage MUST NOT hide an origin.
Physical co-location alone does not establish an edge; the actual supplied input
and its owner must establish it. A required upward construction edge MUST stop
affected work for upstream resolution, rather than being omitted from a mask.

The inventory MUST distinguish construction, activation wiring and runtime
operations and trace their backing/lifetime obligations through teardown. Typed
arguments supplied only to a runtime operation do not automatically establish
construction edges. A callback bound as a required constructor input still does;
this is not a general callback exception. Shared mutation/action value vocabulary
alone does not identify a live model registration/target owner. The actual
executor role in the finite counter is its selected serialization gate, not the
enclosing aggregate. Other presets MUST identify their actual selected executor
from their own factory/owner inventory. These distinctions MUST be established from actual selected symbols
and inputs, not assumed from the existing masks.

For the finite counter, use-case `start(source:repository:deliver:)` and normalized
input `submit(...to:)` MUST be recorded as runtime operations when their peer
arguments are supplied only at call time; any actual construction inputs still
produce edges. Admission notification through the typed consumer-owned wake
contract is separately audited operational behavior. Its backing and any bound
construction input MUST still be traced. This amendment does not declare the
current counter graph valid.

A concrete validator receives immutable descriptors and inert factories
through one initializer or generated construction function owned by its host.
That surface MUST require the following inputs and MUST retain them without
constructing or starting the corresponding live owner:

| Input | Required validation projection |
| --- | --- |
| component factories | one `HostComponentGraphView` record per required role |
| runtime profile storage factory | selected profile, limits, and one exact audit |
| text package factory | package, selected realization, descriptor, and exact `TextResourceValidationResult` |
| four capability contributor factories | exact requirement, role-addressed contributions, and two-candidate workspace |
| endpoint factory | effective value, surface descriptor, payload limits, text realization, and health-owner identity |
| application factories | source minimum transition spacing, maximum callbacks per action, repository/use-case callback bounds, executor limits, admission adapter, action domain/handler, and root-model descriptors |
| input and wake factories | one normalized source, one target-local gate, one non-reentrant requester, and distinct logical domains |
| policy factory | one finite table enumerating every `HostResidualPolicyContext` plus fatal-hook availability |

`HostEndpointConfiguration` is the complete inert endpoint-factory projection.
Its effective value equals the resolver result. Its descriptor, writable
capacity, payload limits, display lifetime/handoff, in-flight count/bytes, and
text realization satisfy every exact SPEC-014 construction relation. Its text
realization is the realization accepted by the stage-2 resource validation.
`healthOwnerCount == 1` and `endpointAndDisplayShareHealthOwner == true`; no
second mutable health record is permitted. The live endpoint constructed after
validation MUST expose values equal to this projection before its first offer;
any difference is SPEC-014's construction invariant.

Only negative graph fixtures may pass a graph view containing missing,
duplicate, out-of-order, cyclic, upward, or unknown records. No production
initializer accepts an untyped collection, service locator, ambient lookup, or
already started owner. `validate()` is the single pure validation entry point
and is callable exactly once per validator lifetime. A second call returns
`.invalid(stage: .graph, error: .invariantViolation)` without reading a later
projection or invoking any owner.

The selected `signalSource` constructor MUST receive its monotonic clock,
scheduling, transport, or interrupt dependencies explicitly through
source-owned concrete contracts. Those contracts remain below
`SignalDataSource`; they are not a cross-host service API or another component
role. Validation proves their presence from the generated or compiler-visible
construction graph and performs no ambient lookup or clock/scheduler call.

`HostPacingPolicy` is valid only when all three time values are nonzero, every
fact bound is nonzero, the checked sum of its three per-window fact bounds is
representable as `UInt16` and no greater than
`cardinality.compactFactCapacity`, and the refusal limit is in `1...255`.
Every first-party Signal Analyzer preset MUST use these exact values:

| Pacing field | Value |
| --- | ---: |
| minimum frame interval | 250,000 microseconds |
| maximum compact-fact service latency | 250,000 microseconds |
| minimum accepted transition spacing per channel | 50,000 microseconds |
| transition-derived facts per service window | 20 |
| activation/bootstrap facts per service window | 2 |
| action-induced facts per service window | 6 |
| maximum retryable refusals | 3 |

The maximum conforming production burst is therefore the checked sum
`20 + 2 + 6 == 28`, leaving four slots of fixed storage margin without relying
on that margin for correctness. Twenty is the maximum produced by four
channels whose accepted transitions are at least 50 milliseconds apart per
channel. Bootstrap consists of exactly the capture snapshot and acquisition-
state current-value callbacks required when observation starts. Execution
admits at most six semantic actions per opportunity; each action may
synchronously cause at most one non-transition repository publication, while
any source transition caused by Start remains in the 20-fact transition
bucket. A first-party source, repository, or use-case adapter that can exceed a
category bound is incompatible with the preset and its declared factory
projection is rejected before activation; the host does not resize storage or
spend the four-slot margin to legitimize an unbounded producer. A producer that
violates its successfully validated projection after activation causes a
runtime-scoped invariant with safety not proven.

The first accepted compact fact after a seal starts one admission service
window. The wake requester returns without synchronous runtime entry, and the
host MUST begin the next `runOpportunity()` no later than 250,000 microseconds
after that fact was accepted. The opportunity seals every fact accepted before
its seal; a fact arriving after the seal begins a later window. The minimum
frame interval may delay derivation until the same deadline but MUST NOT extend
the fact-service deadline. Thus every conforming 28-fact boundary burst fits
the 32-slot ring. Separate admission fixtures prove all 32 physical compact
slots accept and physical fact 33 receives SPEC-009's explicit bounded
rejection; producer fixtures prove a category excess is rejected as an
incompatible host workload. The interval bounds semantic derivation and frame
offers, not physical scan-out. The third retryable refusal exhausts the policy;
no fourth offer is scheduled for that pending intent.
`HostAssemblyReport.maximumCompactFactsPerServiceWindow` is exactly `28`; the
separate `cardinality.compactFactCapacity` remains exactly `32`.

Every first-party cardinality MUST contain exactly these values:

| Field | Value |
| --- | ---: |
| action cases | 6 |
| root model locations | 1 |
| active registrations | 1 |
| staged associations | 1 |
| snapshot fact slots | 1 |
| compact fact slots | 32 |
| reserved failure fact slots | 1 |
| normalized input sources | 1 |

Host kind and profile are fixed:

| Host kind | Runtime profile |
| --- | --- |
| `macOSDynamic` | `dynamic` |
| `macOSStatic` | `static` |
| `raspberryPiDynamic` | `dynamic` |
| `nrf52840Static` | `static` |

These values configure focused limits; they do not create a second storage
owner. The six action codes are exactly `0...5`. Decode is total, and any other
code is invalid. The root target is the one structurally owned
`SignalAnalyzerViewModel` location. The host installs exactly one immutable
`SignalAnalyzerActionHandler`; neither the record nor pointer capture retains
the handler or model.

Every first-party preset carries a `SignalAnalyzerHostWorkload` with
`schemaVersion == 3`. Its `requiredRuntimeLimits` is the exact, complete
`RuntimeProfileLimits` value derived before Swift compilation from one checked-
in descriptor of the fixed portable hierarchy and application workload. The
descriptor, generated manifest, and generated preset values are conformance
inputs and MUST be reviewable. Validation requires
`structuralConfiguration.runtimeLimits == workload.requiredRuntimeLimits`;
there is no independently chosen headroom and no omitted or defaulted
`RuntimeProfileLimits` leaf.

The generator counts every SPEC-006 semantic-node occurrence and every
retained semantic structural identity across both the absent and present
conditional diagnostic shapes. It separately counts every SPEC-008 semantic
render scope (including structural and modifier wrappers), every layout scope,
the greatest active SPEC-008 semantic render traversal depth,
every render text line including empty lines, every positioned glyph, ordinary
render operation, input event, semantic action, completion fact, Canvas
occurrence, live Path element, snapshotted Drawing element, and static callable/
capture requirement using the owning approved Specification's counting rules.
It then constructs every nested semantic, layout, render, render-workspace,
render-sink, execution, observable-state, interaction, Drawing, and optional
static-Canvas limit from those counts. Hierarchy- and application-derived
counts MUST be value-equal across all four manifests. A limit may differ only
when its owning counting rule consumes a preset's immutable extent, payload
bound, or runtime profile; `staticCanvas` is non-`nil` only for static presets.
The paired macOS manifests use the same extent, so every common-profile leaf is
equal. A generated value at the required limit succeeds; the same fixture with
any independently varied leaf below its requirement fails at `.workload` with
`.insufficientWorkloadCapacity`.

For the approved fixed hierarchy, every preset uses these exact semantic
values: 48 semantic nodes, 126 retained structural identities, 14 body
evaluations, 50 modifier applications, 6 action occurrences, and maximum depth
34. The structural maximum is the diagnostic-present shape; the diagnostic-
absent shape retains 124 identities and has 49 modifier applications. Dynamic
semantic candidate and published byte projections are each 4,032 bytes (126
records at 32 bytes). Static projections are each 3,024 bytes (126 records at
24 bytes). These are SPEC-013 profile-store projections and do not alter
SPEC-006 counting meaning.

For the same hierarchy, the diagnostic-present coherent production render
projection and resolved layout each contain 98 scopes at depth 13. Every preset
therefore uses exactly `98` for `layout.maximumScopes`,
`renderWorkspace.maximumSemanticScopes`, and
`renderWorkspace.maximumLayoutScopes`, and exactly `13` for both
`layout.maximumDepth` and `renderWorkspace.maximumTraversalDepth`. The release
text, glyph, and line ceilings are 224 scalars, 224 positioned glyphs, and
128 lines. The prior short-diagnostic fixture measured 129 scalars/glyphs and
21 lines; 96 printable `W` bytes measure 214 scalars/glyphs and 27 lines,
while 96 LF bytes measure 118 positioned glyphs and 117 lines. The ten-slot
scalar/glyph margin and eleven-line margin are retained. All four presets use the same
limits; a target must not truncate or omit the diagnostic to fit them.

The exact resulting profile-store projections are:

| Profile | Semantic candidate | Semantic published | Layout candidate | Render workspace | Total profile storage |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dynamic | 4,032 bytes (126 x 32) | 4,032 bytes (126 x 32) | 3,920 bytes (98 x 40) | 6,272 bytes (98 x 64) | 41,376 bytes |
| Static | 3,024 bytes (126 x 24) | 3,024 bytes (126 x 24) | 3,136 bytes (98 x 32) | 4,704 bytes (98 x 48) | 39,696 bytes |

The semantic candidate/published, layout candidate, and render-workspace
deltas established the earlier profile totals. The Static admission and sealed
regions each subsequently grew by 1,664 bytes to carry full diagnostic facts;
all other schema-3 audit fields remain unchanged.

The contained runtime limits MUST additionally satisfy these production
relations:

- observable locations, registrations, and staged associations each equal
  one;
- Interaction action and hit-region capacities each equal six;
- Execution committed-action capacity is at least six and active input-source
  capacity equals one;
- `workload.semanticActionsPerOpportunity` equals six;
- `requiredRuntimeLimits.maximumSemanticStructuralOccurrences` equals
  `workload.semanticStructuralOccurrences`, and concrete candidate and
  published profile capacities equal that value;
- `actionAndModel.maximumNonTransitionPublicationsPerAction` equals one;
- Execution state-change-fact capacity is at least 34, covering the physically
  separate 1/32/1 fact stores in one sealed sequence namespace;
- every fact store has concrete storage for its exact cardinality and no
  ordinary fact may consume the reserved failure slot; and
- `requiredRuntimeLimits.renderWorkspace.maximumSemanticScopes` equals
  `renderSemanticScopeOccurrences`, `maximumLayoutScopes` equals
  `layoutScopeOccurrences`, `maximumTraversalDepth` equals
  `maximumRenderTraversalDepth`, and `maximumTextLines` equals
  `renderTextLineCount`; and
- every remaining Execution, semantic, layout, render, Drawing, and static-
  Canvas limit equals the corresponding generated
  `workload.requiredRuntimeLimits` value.

Per-cycle input-event and semantic-action limits do not claim that a user can
generate only six events. Their exact nonzero values are recorded in the
manifest. Submission at the configured finite bound succeeds; the first excess
follows SPEC-009's exact capacity refusal and source-sequence cancellation
behavior. Presets MUST test each exact value and may not increase one
dynamically after startup.

Every first-party preset MUST provision at least five Canvas occurrences and
five submitted strokes. The canonical capacity fixture uses one grid Canvas
with one stroke containing twelve two-point subpaths and four trace Canvases
with one stroke each. This fixture is a conservative capacity proof, not a
portable hierarchy requirement. At the admitted 20 transitions per channel
in a five-second visible window, one trace requires at most 202 points and one
subpath. The combined declared minima are therefore:

| Drawing value | Minimum |
| --- | ---: |
| Canvas occurrences | 5 |
| greatest simultaneously live Path points | 202 |
| greatest simultaneously live Path subpaths | 12 |
| submitted strokes / normalized stroke operations | 5 |
| snapshotted points | 832 |
| snapshotted subpaths | 16 |

The host's `ordinaryRenderOperations` is the generated release ceiling for
ordinary operations in the complete fixed portable hierarchy under any
admitted diagnostic. It is `145` for each preset: at most 12 background
operations plus 128 nonempty text-line groups yields 140, with five reserved
slots of margin. The previously measured short-diagnostic count of 30 remains
a fixture observation, not this ceiling. The value MUST be nonzero and
identical across all four presets. `ordinaryRenderOperations + 5` MUST use
checked arithmetic and fit
the runtime render limit, drawing limit, render-sink limit, and endpoint's
reported lower bound. A different value between profiles or hosts is
`invalidWorkload`, not a target customization.

Static presets require nonzero callable-case and capture-byte values and exact
equality with the generated table metadata. Dynamic presets require both
optional values to be `nil`. `runtimeLimits.maximumOrdinaryRenderOperations`
MUST equal the workload's ordinary operation count. All Drawing-limit fields
must admit the declared minima; equality succeeds.

The macOS dynamic and static fixtures use the same logical extent and exact
resource package, and must resolve equal `EffectiveRasterPresentation` values
apart from storage-mechanism evidence. The Raspberry Pi fixture is 240 x 240
and admits a full-width 16-row RGB565 region. The nRF52840 fixture is
320 x 240 and admits a 320 x 4 RGB565 region, 640-byte rows, and exactly 2,560
raster, payload, and in-flight bytes with one slot and no full framebuffer. A
concrete macOS window extent is a host input, but the paired dynamic/static fixtures
MUST use the same immutable extent and reassemble after an extent change.

## Behavior

### Construction and validation

Host validation is pure, bounded, non-reentrant, and stops at the first failure
in `HostValidationStage` raw-value order:

1. prove exactly one owner for every required graph role and the approved
   acyclic import/dependency direction;
2. require the preset's profile to equal the selected storage profile, consume
   one successful SPEC-013 audit, and compare every immutable limit;
3. consume one exact `TextResourceValidationResult` for the selected SPEC-005
   package and realization, reject its precise local error, and retain the
   successfully validated package for the host lifetime;
4. validate the complete workload manifest and every
   `requiredRuntimeLimits` leaf against producer, plan, runtime, render,
   render-workspace, sink, observable, interaction, input, action, fact, and
   Drawing capacities;
5. collect exactly four SPEC-004 contributions, resolve once, and require
   `rasterPresentation` with all five operation bits;
6. require exact equality between the resolved effective presentation and the
   inert SPEC-014 endpoint-factory projection: surface descriptor, payload
   limits, display lifetime, handoff, text raster realization, and health-owner
   identity;
7. validate the six-case action domain, one total handler, one root target,
   publishable target-generation join, and all fact/observable capacities;
8. validate one normalized pointer integration, its target-local presentation
   gate, one non-reentrant wake requester, and distinct logical application
   and mutation domains; and
9. validate the finite pacing table, total SPEC-003 residual policy, required
   fatal hook availability where selected, and diagnostic independence.

No client body, Canvas closure, model attachment, repository observation,
source start, pointer callback, wake request, run opportunity, backend offer,
policy hook, fatal hook, or diagnostic sink is invoked during validation.
The validator may read every `MVPHostResidualPolicyTable` accessor; those are
pure immutable configuration projections, not a
`GiftUIResidualFailurePolicy.decide` invocation, and MUST have no side effect.
Failure retains no partial host and no borrow. Success retains the immutable
configuration, audit, resource package, snapshot, effective presentation, and
report for the complete host lifetime. No live runtime, endpoint, application,
input, wake, policy, diagnostic, source, repository, handler, or model owner is
constructed until all nine stages succeed.

The Drawing structural gate and capability gate are conjunctive. Capability
success cannot repair insufficient Canvas, Path, plan, ordinary-operation, or
sink storage. Structural success cannot manufacture stroke support, encoding,
extent, lifetime, payload, or in-flight compatibility. Canvas capacity fields
MUST NOT be added to SPEC-004's capability vocabulary.

### Activation

After `.valid(report)`, the preset construction function creates one
`MVPHostInstance` in `.valid`. Its first and only `activate()` call performs
these steps in order:

1. construct but do not start the runtime coordinator and endpoint;
2. construct the application executor, source, repository, use cases,
   admission adapter, model, action handler, target access, and root view;
3. attach the one root model during the first runtime candidate;
4. install the admission adapter as both repository sinks on the application
   executor and accept both immediate current-value facts;
5. make input eligible only after the first accepted physical presentation;
6. start acquisition only through an explicit application opportunity; and
7. service later wake and pacing opportunities through the host loop.

Failure at any step performs mandatory containment, stops observation if it
was installed, prevents input eligibility, quiesces the runtime when it was
constructed, enters `.failed`, and returns the original finite
`ActivationFailure` payload to total policy. Success enters `.active` and
returns `.active`. Calling `activate()` in any state other than `.valid` is a
reentrancy invariant, performs no owner call, and returns that exact invariant
in the preset's activation-failure sum. Activation never substitutes a smaller
UI or alternate target graph.

### Opportunity and pacing

Operational wake validation is separate from construction graph shape. The
host MUST bind one typed consumer-owned requester to platform scheduling and
prove that runtime-owned admission notification uses that binding with the exact
runtime/profile identity and valid backing. There MUST remain exactly one
SPEC-009 canonical reason set and one outstanding bit. Each queued fact MUST
record its accepted-fact time at the supplied clock even behind an existing
nonfact wake; rejected/invalid/unavailable submissions MUST emit no admitted-work
notification. The binding MUST remain non-suspending/non-reentrant, survive
accepted notifications during a cycle until the next sealed opportunity, and
become unavailable before backing release. Separate activation and teardown
proofs MUST cover installation, partial failure, quiescence and backing-last
release. A graph pass MUST NOT substitute for these proofs.

An empty-to-nonempty SPEC-009 wake-reason transition requests one host wake.
The wake integration records pending work and returns without entering the
runtime. The host provides a serialized runtime opportunity at or after the
next permitted 250-millisecond frame boundary and no later than the active
admission service-window deadline. `runOpportunity()` is legal only in
`.active`, where it wraps the coordinator result in `.cycle`. Every other-state
call returns `.invalidLifecycle`, maps as a host reentrancy invariant, and
invokes no runtime owner. Facts remain ordered and are not coalesced; only wake
requests and dirty intent may coalesce.

The host does not begin a runtime opportunity before the next permitted frame
boundary. At that boundary the runtime seals and applies all selected admitted
work and performs its approved mutation, derivation, publication, and offer
sequence. A new revision supersedes older pending presentation intent in
constant space.

Backpressure retains pending intent without incrementing the retryable-refusal
counter and schedules a later paced opportunity. Retryable refusal records the
checked count and schedules a later paced opportunity only while the count is
less than three. Count three marks the required presentation facility
unavailable and quiesces presentation-coupled input. Non-retryable refusal
does so immediately. No recovery replays a fact, action, Canvas closure, plan,
operation stream, or refused payload.

### Input and action dispatch

Concrete input drivers normalize and calibrate outside GiftUI. The host-local
gate attaches the current physical presentation revision and drops stale,
unknown, unavailable, malformed, out-of-order, or over-capacity phases before
runtime admission. Runtime admission independently revalidates provenance.

The runtime joins candidate actions with the publishable root target
generation. Dispatch revalidates identity, action generation, enabled state,
and target generation, borrows the current model for that exact generation,
and synchronously invokes the one handler in mutation phase. The handler may
enter the application executor through the explicit use-case adapter. Any
synchronous repository callback stops at fact admission for a later cycle and
cannot reenter model mutation.

### Operational state and teardown

The capability snapshot, graph, resources, profile, policies, and capacities
remain immutable. Endpoint and display health is mutable operational state and
does not change the snapshot. After presentation responsibility transfers, a
device fault is recorded in health and the one-shot stream is drained as
required by SPEC-014; it cannot become a refusal.

Teardown is explicit, synchronous, idempotent, and ordered:

1. refuse new application delivery and normalized input;
2. stop source delivery and detach both repository observations;
3. cancel pointer sequences and pending host callbacks;
4. quiesce the runtime and complete mandatory active-cycle finalization;
5. retire the root observable registration and committed routing state;
6. release endpoint, resource, backend, display, input, and platform owners;
7. reset profile storage only after quiescence; and
8. invalidate the assembly report's runtime use without reusing identity
   generations.

Restart after terminal unavailability, identity exhaustion, graph change,
resource change, extent change, or policy change constructs a fresh complete
host. It does not reactivate the old runtime.

## State / Lifecycle

```text
validator: unvalidated -> validating -> invalid
                              |
                              +-> valid report -> instance: valid -> activating -> active -> quiescing
                                                                  |             |          |
                                                                  +-> failed    +----------> quiescent
```

`invalid` is terminal for the validator and exposes no host instance. `failed`
and `quiescent` are terminal for an instance. Validation and activation are
non-reentrant. An active host has exactly one runtime, endpoint, resource
package, capability snapshot, root model target, handler, application executor,
wake integration, and policy table.

## Capability Requirements

The host constructs a required `RasterPresentationRequirement` with all five
operation bits, the preset's exact logical extent,
`.synchronousBorrowedOneShot`, admitted canonical encodings and submission
lifetimes, exact finite byte ceilings, and `.required` absence. It inserts
exactly one contribution for render producer, raster backend, surface/display,
and host resource policy and resolves exactly once with a two-candidate
workspace.

Any unavailable result rejects startup and maps through SPEC-004's exact
SPEC-003 condition mapping. Optional absence is not permitted for the Signal
Analyzer. Runtime health never triggers resolution again.

## Backend Requirements

The selected endpoint MUST conform to SPEC-014 and exactly match the resolved
effective value. Hosts expose normalized input as a sibling integration seam;
drivers and backends do not dispatch application actions. The Raspberry Pi
host targets `armv6-unknown-linux-gnueabihf` and MUST verify `armv6l` before
connected deployment. The nRF52840 host targets `nrf52840dk/nrf52840`, uses the
bundled `armv7em-none-none-eabi` module with Cortex-M4F hard-float flags, and
requires VFP calling-convention evidence before a connected flash claim.

Connected deployment, service restart, or board flashing is not performed by
this contract and requires a separate explicit user request.

## Error Handling

Every `HostConfigurationError` retains its associated local payload through
owner mapping. Host-owned validation errors map to a SPEC-003 failure with
`.hostComposition` origin and `.runtime` scope. Focused unavailable/error
payloads retain their owning mappings and are not collapsed to a generic host
error.

Host-owned validation errors use this exact shared-condition mapping:

| Host error | SPEC-003 condition | Containment |
| --- | --- | --- |
| `duplicateRole`, `missingRole`, `invalidGraph`, `profileMismatch` | `invalidValue` | `contained` |
| `invalidWorkload` | `invalidValue` | `contained` |
| `invalidActionDomain`, `invalidModelTarget`, `invalidInputIntegration`, `invalidWakeIntegration`, `invalidPacingPolicy` | `invalidValue` | `contained` |
| `insufficientWorkloadCapacity` | `capacityExhausted` | `contained` |
| `arithmeticOverflow` | `arithmeticOverflow` | `contained` |
| `invalidEndpointDescriptor`, `incompleteFailurePolicy`, `invariantViolation`, repeated validation | `invariantViolation` | `safetyNotProven` |

`invalidRuntimeProfile` preserves SPEC-013's exact mapping.
`capabilityUnavailable` preserves SPEC-004's producer-specific mapping with
`.capability` origin. `invalidEndpointDescriptor` is the pure descriptor form
of SPEC-014's effective-value/component construction mismatch and therefore
uses its exact `.invariantViolation`, `.hostComposition`, `.runtime`,
`.safetyNotProven` mapping even though validation detects it before a live
endpoint is constructed. A mismatch returned by an already constructed
endpoint is the same SPEC-014 invariant, never a host `invalidValue`.

`invalidTextResources(error)` uses SPEC-005's exact target-host adapter mapping:

| `TextResourceValidationError` | SPEC-003 condition | Origin | Scope | Containment |
| --- | --- | --- | --- | --- |
| `unsupportedSchema`, `invalidCount`, `malformedMetrics`, `malformedMapping`, `malformedRasterRecord` | `invalidValue` | `hostComposition` | `runtime` | `contained` |
| `invalidIdentity`, `incompatibleViews`, `integrityMismatch` | `invalidIdentity` | `hostComposition` | `runtime` | `contained` |
| `capacityExceeded` | `capacityExhausted` | `hostComposition` | `runtime` | `contained` |

A focused observable, interaction, Drawing, input, or backend error preserves
its approved owner mapping. Host mapping never changes an owner-selected
condition merely because validation observed it.

`HostOpportunityResult.invalidLifecycle` and repeated `activate()` map to
`.reentrancyViolation`, `.hostComposition`, `.runtime`, and
`.safetyNotProven`. They invoke no assembled owner before mechanical
quiescence and the `safetyNotProven` policy route.

The detecting owner performs mechanical containment, the runtime coordinator
applies mandatory cycle/frame effects, and only then may the host invoke a
total residual policy with a valid allowed set. Policy cannot repair startup,
weaken containment, reinterpret failure as success, retry without the fixed
bound, or mutate capability. A result outside `allowed` or incomplete policy
table is an invariant failure; the host quiesces before an optional fatal hook.

The validator itself never invokes policy. Each first-party policy table is a
generated, exhaustively switched value whose construction proves all nine
contexts before it is supplied to the validator. After `validate()` returns
any ordinary failure other than a policy-table defect, the outer bootstrap
adapter discards all validation projections, constructs the correlated
SPEC-003 outcome, and invokes the already complete table exactly once with
`startupValidation`. A policy-table defect or out-of-allowed result is not
routed through that defective table: the adapter records `.safetyNotProven`,
mechanically quiesces, and invokes the separately configured fatal hook only
when its availability was proven independently.

Host routing is exhaustive at the composition boundary:

| Observed outcome | Host context or no call | Additional precondition |
| --- | --- | --- |
| successful validation, activation, opportunity, offer, or teardown | no policy call | success remains success |
| ordinary validation failure other than a policy-table defect | `startupValidation` | validator has returned and projections are discarded |
| policy-stage defect or invalid policy result | no call through the defective table | mechanical safety quiescence precedes an optional proven fatal hook |
| activation failure | `activation` | activation containment has completed |
| endpoint backpressure | `presentationBackpressure` | latest intent remains pending and refusal count is unchanged |
| retryable refusal with retained count below three | `presentationRetryableRefusal` | latest intent remains pending |
| third retryable refusal, non-retryable refusal, or required presentation loss | `presentationUnavailable` | pending intent is cleared and presentation-coupled input is quiesced |
| candidate failure for which its owning approved contract permits a choice and a prior complete root exists | `containedCandidateFailure` | complete candidate is discarded and prior root is preserved |
| stale observable attachment or stale registration for which its owning contract permits a choice | `staleInputOrRegistration` | stale work is rejected without addressing reused identity |
| post-acceptance backend/display fault | `backendOperationalFailure` | one-shot drain and health update have completed |
| runtime-scoped reentrancy, invariant, or other safety-not-proven failure | `safetyNotProven` | partial work is discarded and no later normal cycle is admitted |
| target-local stale/unknown input gate drop, ordinary pointer cancellation, SPEC-010 contained phase violation, or any focused contract row that says no residual policy call | no policy call | the owning mandatory cancellation or dirty-rederivation effect is final |

An owning approved contract's explicit no-policy row takes precedence over a
host context that could otherwise appear similar. No outcome may route to more
than one row, and a downstream application context may not replace one of
these host-owned routes.

The concrete `MVPHostResidualPolicy` is total over the following table. The
host constructs inputs only after the listed mandatory effects and with the
exact allowed set. Its selected disposition is fixed; no first-party preset
may choose a different row.

| Context | Mandatory state before policy | Allowed | Selection |
| --- | --- | --- | --- |
| `startupValidation` | partial construction discarded; no runtime work admitted | `quiesceAffectedScope` | `quiesceAffectedScope` |
| `activation` | observation/source/input stopped; partial activation contained | `quiesceAffectedScope` | `quiesceAffectedScope` |
| `presentationBackpressure` | candidate aborted; latest intent pending; count unchanged | `requestPacedRetry`, `quiesceAffectedScope` | `requestPacedRetry` |
| `presentationRetryableRefusal` below three | candidate aborted; checked count retained; latest intent pending | `requestPacedRetry`, `quiesceAffectedScope` | `requestPacedRetry` |
| `presentationUnavailable` | pending intent cleared; facility unavailable; input quiesced | `quiesceAffectedScope` | `quiesceAffectedScope` |
| `containedCandidateFailure` with a prior complete root | candidate discarded; prior publication and model preserved dirty as required | `continueOperation`, `quiesceAffectedScope` | `continueOperation` |
| `staleInputOrRegistration` | stale work rejected and affected sequence cancelled; current state preserved | `continueOperation` | `continueOperation` |
| `backendOperationalFailure` after responsibility transfer | stream drained; health updated; input quiesced | `quiesceAffectedScope` | `quiesceAffectedScope` |
| `safetyNotProven` | partial work discarded; no later normal cycle admitted | `quiesceAffectedScope`, `invokeFatalHook` | `quiesceAffectedScope` |

Backpressure uses `attemptOrdinal == 0` and `attemptLimit == 3`; because it
does not consume the refusal budget, every separately constructed
backpressure input uses those same values. Retryable refusal uses the retained
pre-increment count as its ordinal: `0` after the first refusal and `1` after
the second, with limit `3`. The third refusal observes prior ordinal
`2`; retry is no longer allowed, so it constructs no retry input and enters
`presentationUnavailable`.
All non-retry contexts use ordinal `0` and limit `1`. An initial candidate
failure with no prior root is activation failure, not
`containedCandidateFailure`. Application-specific residual contexts and
choices remain owned by the eventual approved SPEC-001 reconciliation; they
must compose with, and cannot weaken, this host table.

Diagnostics are optional bounded projections after authoritative outcome and
health transitions. Disabled, filtered, saturated, dropped, or failing
diagnostics MUST produce identical validation results, policy inputs,
dispositions, action/fact behavior, and user-visible state.

## Native Static typed-backed construction coverage — approved 2026-10-24

Under [ADR-041](../adrs/adr-041-native-static-typed-model-backing.md) and the
[dated human approval](../iterations/iteration-003-review/p08-native-typed-backing-approval.md),
Native Static host/component construction MUST use caller-supplied concrete typed
model backing and separate bounded ownership bookkeeping through the existing
checked factory. This replaces generic owning-convenience construction coverage;
it does not waive any generic scoped-operation, refusal or lifecycle observation.

**HC-TB-001:** matching component prerequisites and model/host controls MUST retain
the same generic behavioral oracle, identity/generation/phase/report cases,
independent ownership, populated destruction and early-error/activation cleanup.
Where one owner formerly persisted across repeated activation/failure iterations,
the caller ledger and backing MUST persist across those iterations; recreating them
to erase state is invalid. Charge backing setup, rejected construction and final
destruction and verify current caller/callee non-relocation and storage/text cost.
Preserve Dynamic controls and Embedded owner/adapter behavior. No public API removal,
new factory/slot representation, P09 migration, unit waiver or resource relaxation
follows; all other host, four-route and P08 acceptance obligations remain.

## Performance Requirements

- Validation must use bounded caller-owned or inline storage and perform no
  heap allocation on static presets.
- Capability resolution occurs once; steady-state snapshot access invokes the
  resolver zero times.
- Static construction, steady-state opportunities, action dispatch, fact
  admission, and teardown use no heap allocation, reflection, tasks, threads,
  exceptions, Objective-C runtime, or dynamically growing collection.
- Every first-party preset records exact configured limits, storage-audit
  fields, endpoint and payload bytes, application storage, host-policy bytes,
  stack high-water, linked RAM, and linked flash separately.
- The nRF52840 assembled image must remain within the approved SPEC-004 and
  SPEC-014 aggregate and incremental budgets and report the complete host cost;
  host accounting cannot hide bytes inside another owner.
- Under the 80-fact-per-second workload, facts are admitted without rejection,
  change reports coalesce, and frame derivation is paced at four per second.
- Validation, opportunity, and teardown latency evidence records the compiler,
  optimization mode, target triple, fixture, and repetition method.

## Compatibility

The 2026-10-02 opportunity amendment is a package-SPI source change. Framework
fixtures use `HostOpportunityResult<RuntimeOwnerFailure>`; application hosts
use the finite owner-failure sum configured for their SPEC-013 coordinator.
The exact failure and execution context must reach the existing owner adapter
and residual policy boundary, including application rejection after partial
mutation. Narrowing to a framework error, fabricating an invariant failure,
or relying on a diagnostic record is forbidden. Existing containment,
finalization, quiescence, policy, resource, and lifecycle requirements remain
unchanged. SPEC-009's owner/failure/cycle-result ceilings still apply.

The four host presets are source-level package SPI, not stable ABI or a
persistent configuration format. Static generation may specialize wiring;
dynamic hosts may use bounded references and existentials. Both preserve the
same values, ordering, outcomes, capacities, and portable Presentation.

Schema-1 and schema-2 generated workload manifests are historical inputs and
MUST be regenerated as schema 3 before compilation. Validation rejects any
other schema version; there is no runtime defaulting or migration path for the
render-workspace or semantic-structural fields.

Legacy platform-owned stacks, ambient lookup, direct sink-to-ViewModel
mutation, closure-retaining portable Button actions, mutable capability
registries, and target-specific reduced presentations are incompatible.

## Testing Requirements

The shared opportunity boundary must forward exact framework and application
failure cases in Dynamic and Static profiles, with diagnostics disabled and
after partial admitted-work application. Tests must preserve execution context
and the existing containment-before-policy ordering, retain dirty state without
replaying effects, and prove that a semantic wake does not resume a quiescent
host. Measure every production carrier specialization within SPEC-009's
existing ceilings and revalidate the assembled host budgets.

The repository MUST provide `scripts/contracts/run-spec-015.sh`. From the
repository root it runs hardware-free macOS dynamic/static execution fixtures,
Raspberry Pi ARMv6 compile/link fixtures, and nRF52840 Embedded Swift
compile/link fixtures, exits nonzero on failure, and writes generated evidence
only below `.build/spec-015/`.

Required tests include:

- every validation stage success and each missing, duplicate, out-of-order,
  truncated, cyclic, upward, unknown-bit, malformed, mismatched, overflowing,
  and insufficient input, including a proof that no later projection is read;
- generation of all four schema-3 workload manifests from the checked-in
  hierarchy descriptor, exact equality for every `RuntimeProfileLimits` leaf,
  success at each requirement, and failure when each leaf is independently
  lowered or made unequal; this includes independent coverage of all four
  render-workspace counts, semantic structural occurrences, and exact
  wrapper/modifier traversal-depth fixtures;
  a leaf whose lower value is not constructible must instead prove that its
  owning initializer rejects that value;
- all permutations of capability contribution order and exact effective-value
  equality with the selected endpoint;
- independent failure of the Drawing and capability gates;
- every `TextResourceValidationError` with its exact three-way SPEC-005
  condition mapping, plus resource-identity and lifetime mismatch;
- inert endpoint-descriptor mismatch and already-constructed endpoint mismatch,
  both with SPEC-014's exact safety-not-proven mapping and no live-owner call
  during validation;
- exact eighteen-role direct construction inventories and masks for both
  profiles, including each mandatory borrowed/retained input, backing and derived
  configuration origin; hidden-origin, callback-indirection and actual upward
  construction negatives; distinguish operation-only arguments and shared value
  vocabulary from live construction dependencies without dropping lifetime audits;
- independently test operational wake binding identity, one canonical reason
  set/outstanding bit, queued-only notification, every fact deadline behind a
  nonfact wake, cycle-time notification, coalescing, no reentry, stopped-producer
  rejection, partial activation/teardown and backing expiry;
- dynamic/static graph, limit, action, fact, and transcript equivalence;
- six total action decodes, invalid codes, model replacement, stale target
  generations, pointer cancellation, and reentrant application callbacks;
- same-thread and distinct-executor application/mutation-domain fixtures;
- wake coalescing, 250-millisecond minimum frame pacing, service-window
  deadlines just before, at, and just after 250 milliseconds, accepted 28-fact
  production bursts, independent acceptance of all 32 physical compact slots,
  explicit rejection of physical fact 33 and of each producer-category excess,
  backpressure, refusal counts one through three, supersession, terminal
  unavailability, and no replay;
- every residual-policy routing row, every explicit no-policy row,
  startup-policy timing after validator return, all allowed/selected pairs,
  diagnostic omission, and fault injection;
- construction-function failure without an instance, activation failure at
  every step, illegal-state API calls, and idempotent teardown from every
  instance state;
- exact Pi 240 x 240 and nRF52840 320 x 240 capability/backend joins;
- forbidden-import and portable-source scans; and
- zero-allocation/static-runtime and resource-accounting evidence.

Human approval requires this complete fixture contract, not pre-approval
implementation. The runner, fixture implementations, and passing evidence are
required before the feature may transition to `implemented`, and implementation
work starts only after Spec approval. Connected PiScreen and nRF52840 TFT
display/input checks are later conformance evidence and must name the hardware,
software, transport, and observed architecture separately.

## Acceptance Criteria

- [ ] **HC-001:** Metadata, manifest, portfolio, and every governing upstream
  artifact link SPEC-015 without granting approval to SPEC-001.
- [ ] **HC-002:** Pure validation processes the nine stages in fixed order,
  stops at the first failure, invokes no runtime/client/external behavior, and
  retains no partial assembly; the preset construction function exposes an
  instance only after a valid report.
- [ ] **HC-003:** Graph fixtures prove exactly eighteen ordered role records and
  the exact direct construction edges for actual factories, including all
  mandatory borrowed/retained inputs, backing and derived configuration origins;
  missing/hidden/self/unknown/upward/cyclic construction edges reject before any
  later projection. An explicit construction/activation/operation inventory and
  complete backing/lifetime audit accompany the masks. Operation-only typed
  arguments and value vocabulary are classified consistently. Separate operational
  tests prove typed wake-binding identity, the single canonical reason set and
  outstanding bit, queued-only notification, coalescing, fact deadlines, no reentry
  and partial-failure/quiescence/backing-last teardown. Both profiles preserve
  lower-contract module imports, `GiftUI` as the sole portable import, and no
  platform-owned semantic stack or ambient lookup. Graph shape alone is not a
  pass for operational or lifetime duties.
- [ ] **HC-004:** Each preset consumes one exact successful SPEC-013 audit,
  requires equality with its complete schema-3 workload-derived limits, and
  rejects every independently mismatched profile, limit leaf, storage, static
  Canvas table, or byte total. Each preset has exactly 224 layout text-scalar,
  layout glyph, render glyph, and sink glyph slots, plus 128 layout and render-
  workspace text-line slots.
- [ ] **HC-005:** The five-Canvas workload proves the 202 live-point, 12 live-
  subpath, five-stroke, 832 plan-point, and 16 plan-subpath minima; generated
  render structural counts and the 145 ordinary/150 combined operation
  ceilings are equal across all hosts and fit every producer, runtime,
  render-workspace, render, and sink bound; a full 96-byte ASCII diagnostic
  yields exactly 214 scalar/glyph
  occurrences and fits the amended 224-slot limits without truncation; 96 LF
  bytes fit the 128-line bound; valid 96-byte printable and mixed-line
  diagnostics pass render preflight and production within 150 operations.
- [ ] **HC-006:** Structural Drawing capacity and `rasterPresentation` resolve
  as independent conjunctive gates; neither repairs the other and no Drawing
  capacity enters SPEC-004 vocabulary.
- [ ] **HC-007:** Capability resolution uses exactly four role contributions,
  all five operation bits, immutable required absence behavior, one resolver
  call, and an endpoint exactly equal to the effective value.
- [ ] **HC-008:** One exact compatible text package, metrics view, raster view,
  and realization remain immutable and borrowed only within approved lifetime;
  all nine validation errors preserve SPEC-005's exact mapping.
- [ ] **HC-009:** All presets configure six action cases, one handler, one root
  location/registration/staging record, fact capacities 1/32/1, and one input
  source; every invalid code, stale generation, and replacement race fails
  closed, and no action record or pointer capture retains the host-owned model
  or immutable handler.
- [ ] **HC-010:** Same-thread and distinct-executor fixtures preserve bounded
  fact admission, later mutation, no reentrant model mutation, ordered
  application, and equivalent transcripts. Exact application rejections after
  partial mutation survive the shared opportunity carrier without effect replay.
- [ ] **HC-011:** Wake requests never enter the runtime synchronously; the frame
  interval and maximum fact-service latency are both 250,000 microseconds; the
  exact 20/2/6 production burst fits 32 slots with four-slot margin, all 32
  physical slots accept, and physical fact 33 and each category excess are
  rejected; retryable-refusal attempts terminate on count three, backpressure
  does not increment the count, and no semantic or payload replay occurs.
- [ ] **HC-012:** The total policy matrix runs only after mandatory effects,
  routes each host outcome exactly once, performs every owning no-policy row,
  selects only allowed dispositions, quiesces without consulting a defective
  table, and is unchanged by every diagnostic configuration and fault. The
  configured cycle owner-failure sum and execution context reach this boundary
  without narrowing or diagnostic-only preservation.
- [ ] **HC-013:** macOS dynamic/static fixtures share extent and effective
  semantics; Pi resolves 240 x 240 with a 240 x 16 RGB565 region; the
  nRF52840 fixture resolves 320 x 240 with a 320 x 4 region, 640-byte rows,
  and 2,560-byte raster/payload/in-flight bounds without a full framebuffer.
- [ ] **HC-014:** Activation and teardown tests cover every intermediate state,
  prevent stale callbacks/input/reports, retire identities without reuse, and
  require fresh assembly after terminal unavailability or immutable change.
- [ ] **HC-015:** The static preset evidence reports zero prohibited runtime
  dependencies and allocation, plus exact RAM, stack, flash, profile, host,
  application, capability, backend, and staging costs under pinned toolchains.
- [ ] **HC-016:** `scripts/contracts/run-spec-015.sh` runs all hardware-free
  fixtures from the repository root and confines generated evidence to
  `.build/spec-015/`.
- [ ] **HC-017:** Connected-target requirements remain separately labeled
  downstream conformance evidence and no simulator/build result is presented
  as Raspberry Pi or nRF52840 hardware validation.
- [ ] **HC-018:** `MVPHostInstance` activation, opportunity, and teardown calls
  follow the finite lifecycle, reject illegal-state entry without owner calls,
  preserve exact local failure payloads, and expose the validated report.

## Implementation Notes

One small immutable preset value per executable is preferable to a generic
runtime registry. Static presets may be generated alongside typed observable
and Canvas tables, provided generated Swift and its input descriptor are
checked and inspectable. Dynamic presets can instantiate the same logical
records with bounded retained owners.

The ordinary render-operation ceiling is emitted by the deterministic
manifest generator from the fixed hierarchy's structural bound and checked
into the four preset expectations; it is not discovered by executing a client
body during host validation. The short-diagnostic operation count is retained
as separate measured conformance evidence.

## Open Issues

The maintainer explicitly approved the focused opportunity amendment together
with the SPEC-013 shared-pipeline amendment on 2026-10-02. SPEC-013 Milestone 9
includes the host carrier repair and its cross-profile boundary tests;
SPEC-001 T10.5/T10.6 remain blocked until that repair is verified. Approval
does not establish implementation or conformance.

The `KMRTM24024-SPI` nRF preset and geometry were approved with
SPEC-001/004/014 on 2026-09-27. The actual display controller, touch
controller, wiring, and logical orientation still
need hardware confirmation; the previous 480 x 320 preset evidence cannot
prove this replacement.

The earlier schema-3 render-workspace additions and coordinated SPEC-013
amendment were explicitly reapproved on 2026-09-12. Approved SPEC-001 preserves this contract's
fact-burst, failure normalization, deterministic mock trace, diagnostic, and
exact host-fixture alignment.

## Deferred and Follow-up Work

[FW-043](../future-work/fw-043-linux-dynamic-bounded-counter-trace.md) captures
a possible Linux Dynamic bounded trace writer. It remains deferred because no
exact current Pi stdout oracle or local ARMv6 execution path is available; the
P08 linked proof is retained as frozen, unmet evidence under the
[approved freeze and certification transfer](../iterations/iteration-003-review/p08-freeze-and-certification-transfer.md).
This capture does not authorize restarting old-composition certification.

[FW-038](../future-work/fw-038-scoped-contract-validation-cost.md) captures the
repeated full-source cost of P08 scoped compiler validation. It adds no current
driver change, omitted check or evidence exception.

- ADR-038's construction/operation separation may help future composition work,
  but [FW-035](../future-work/fw-035-generated-view-graph-for-interchangeable-frontends.md)
  and [FW-009](../future-work/fw-009-shared-delegated-service-foundation.md) remain
  captured. No frontend/IR, generated topology or service framework is added.

[FW-030](../future-work/fw-030-application-integration-experience.md) captures
the maintainer's request to assess easier application/backend integration.
A separate-consumer study could identify reusable host and build tooling
without adding a public integration API or changing this MVP contract.

[FW-022](../future-work/fw-022-contract-accurate-embedded-target-simulator.md)
subsequently captures a possible post-MVP contract-accurate embedded-target
simulator. It does not amend this contract, add an MVP host, or replace any
connected-target evidence.

Existing contextual items remain outside MVP and are not newly related to this
Specification:

- FW-006 preserves optional generated target-configuration tooling;
- FW-009 preserves a shared delegated-service foundation until multiple
  approved consumers justify it; and
- FW-018 preserves live surface reconfiguration, which requires a fresh host
  under this MVP contract.

## References

- [P08 checked State serialization — derived draft design](../implementation-designs/spec-015-p08-checked-state-serialization.md); renewed bounded activity, no contract or conformance change.

- [P08 complete Native cold pipeline correction — derived draft design](../implementation-designs/spec-015-p08-native-cold-pipeline.md)

- [P08 Native cold Static candidate](../implementation-designs/spec-015-p08-native-cold-static.md)
  is a derived draft under the maintainer's strict-contract direction, not a waiver
  or implementation/conformance claim.

- [P08 prepared-lending proposal](../implementation-designs/spec-015-p08-prepared-lending.md)
  is a derived draft private realization, not source authority or a resource amendment.

- [P08 completion/resource assessment](../implementation-designs/spec-015-p08-completion-resource-assessment.md)
  is a derived draft assessment; it changes no contract, bound or allowance.

- [P08 structured construction/observation design](../implementation-designs/spec-015-p08-structured-operations.md)
  is a derived draft realization, not a contract/resource amendment or fit claim.

- [P08 scoped storage ownership design](../implementation-designs/spec-015-p08-scoped-storage-ownership.md)
  is the non-authoritative SO-02 realization note for independent review.
  Implementation/fit and all SO criteria remain unproved.

- [Bounded RFC-014 implementation sequence](../iterations/iteration-003-review/rfc-014-implementation-plan.md).

- [SPEC-015 Implementation Plan](../implementation-plans/spec-015-implementation-plan.md)
- [P08 Stack Materialization Design (draft; no resource amendment)](../implementation-designs/spec-015-p08-stack-materialization.md)
- [P08 Typed Stage Realization Design (draft; private fixture realization)](../implementation-designs/spec-015-p08-typed-stage-realization.md)
- [SPEC-015 Conformance Report](../conformance/spec-015-conformance.md)
- [Generated Workload and Presets Implementation Design](../implementation-designs/spec-015-generated-workload-and-presets.md)
- [Wake and Pacing State Implementation Design](../implementation-designs/spec-015-wake-and-pacing.md)
- [Four-Host Application Join Implementation Design](../implementation-designs/spec-001-four-host-application-join.md)
- [GiftUI MVP Scope](../iterations/iteration-001-mvp.md)
- [GiftUI MVP Specification Portfolio](../roadmap/MVP_SPECIFICATION_PORTFOLIO.md)
- [Feature Lifecycle](../engineering/FEATURE_LIFECYCLE.md)
- [Documentation Rules](../engineering/DOCUMENTATION_RULES.md)
- [AI Agent Rules](../engineering/AI_AGENT_RULES.md)
- [SPEC-001](spec-001-signal-analyzer-reference-application.md) (approved downstream application contract)
- [SPEC-003](spec-003-failure-outcomes-and-containment.md)
- [SPEC-004](spec-004-capability-contribution-and-resolution.md)
- [SPEC-005](spec-005-text-resources.md)
- [SPEC-009](spec-009-execution-cycle-and-frame-handoff.md)
- [SPEC-010](spec-010-observable-reference-state.md)
- [SPEC-011](spec-011-interaction.md)
- [SPEC-012](spec-012-canvas-path-stroke-drawing.md)
- [SPEC-013](spec-013-runtime-profiles.md)
- [SPEC-014](spec-014-backend-integration.md)
- [ADR-001](../adrs/adr-001-signal-analyzer-application-boundaries.md)
- [ADR-034](../adrs/adr-034-five-second-transition-capture.md)
- [ADR-004](../adrs/adr-004-portable-fixed-signal-analyzer-presentation.md)
- [ADR-006](../adrs/adr-006-shared-semantics-runtime-profiles.md)
- [ADR-007](../adrs/adr-007-integration-ownership-and-host-composition.md)
- [ADR-008](../adrs/adr-008-module-dependency-graph-and-package-topology.md)
- [ADR-012](../adrs/adr-012-bounded-handoff-refusal-recovery.md)
- [ADR-015](../adrs/adr-015-layered-failure-disposition.md)
- [ADR-016](../adrs/adr-016-non-authoritative-diagnostics.md)
- [ADR-017](../adrs/adr-017-capability-and-operational-state-planes.md)
- [ADR-018](../adrs/adr-018-fixture-driven-typed-capabilities.md)
- [ADR-019](../adrs/adr-019-bounded-host-capability-resolution.md)
- [ADR-020](../adrs/adr-020-raster-presentation-capability.md)
- [ADR-023](../adrs/adr-023-exact-font-resource-identity.md)
- [ADR-026](../adrs/adr-026-profile-equivalent-bounded-observable-state.md)
- [ADR-027](../adrs/adr-027-bounded-presentation-fact-admission.md)
- [ADR-031](../adrs/adr-031-bounded-canvas-failure-and-startup-gate-integration.md)
- [ADR-033](../adrs/adr-033-bounded-application-actions-and-model-target-dispatch.md)

### Amendment execution — 2026-10-02

Authorized owner repair began under SPEC-013 T9.1 after implementation-readiness
assessment. The amended contract is now implementing; approval records above
remain historical and do not establish conformance.

## Deferred and Follow-up Work — iteration closeout

- [FW-032](../future-work/fw-032-nrf-performance-improvement.md): deferred follow-up under the approved closeout exception.
- [FW-033](../future-work/fw-033-connected-validation-follow-up.md): deferred follow-up under the approved closeout exception.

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
