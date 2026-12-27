---
id: SPEC-001
feature: signal-analyzer
title: Signal Analyzer Reference Application Contract
status: approved
authors:
  - Yauheni Lychkouski
created: 2026-08-14
updated: 2026-11-09
proposal:
  - PROPOSAL-002
  - PROPOSAL-007
related_rfcs:
  - RFC-012
  - RFC-001
  - RFC-008
  - RFC-009
  - RFC-011
  - RFC-014
related_adrs:
  - ADR-001
  - ADR-034
  - ADR-004
  - ADR-011
  - ADR-014
  - ADR-015
  - ADR-016
  - ADR-024
  - ADR-025
  - ADR-026
  - ADR-027
  - ADR-037
  - ADR-029
  - ADR-030
  - ADR-031
  - ADR-033
  - ADR-035
  - ADR-036
related_specs:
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
  - SPEC-013
  - SPEC-014
  - SPEC-015
related_future_work:
  - FW-023
  - FW-024
  - FW-025
  - FW-026
  - FW-027
  - FW-028
  - FW-032
  - FW-033
related_explorations:
  - EXP-001
related_spikes: []
supersedes: []
superseded_by: []
target_milestone: MVP
---

# SPEC-001: Signal Analyzer Reference Application Contract

> [I4–I5 Static transition](../reviews/rfc-013/q06/static-runtime.md) ·
> Target and evidence changes await owner review. This contract remains in force.

> **RFC-014 amendment approved — 2026-10-10.** Eugene explicitly approved the
> coordinated amendments presented in `9b2ff666` and requested a precisely scoped
> implementation plan. [Approval record](../iterations/iteration-003-review/rfc-014-spec-approval.md).
> The amendment section controls conflicts with the retained baseline realization.
> Earlier completed evidence applies to `53740a73`, not to this new implementation.

**Current disposition — 2026-10-03:** The maintainer explicitly directed
performance work to future iterations and closure of the remaining Specifications.
[Recorded authorization](../../Tests/ContractFixtures/SPEC001/Evidence/milestone-10/iteration-closeout-20261003/remaining-spec-transition-approval.md) closes SPEC-001, SPEC-011, and SPEC-015
as `implemented` with approved exceptions for measured timing failures and
missing connected evidence. The original requirements and raw results are retained.
FW-027/FW-032 track performance; FW-031/FW-033 track connected validation.
Earlier open-gate statements below describe the pre-approval history.

> **Approval status:** Explicitly approved by the maintainer after
> reconciliation against approved SPEC-002 through SPEC-015, including the
> SPEC-015 host-configuration contract. This Specification is authoritative
> for implementation planning and implementation. Governed implementation
> began on 2026-09-13; the `implemented` transition remains a separate human
> decision after conformance review.
>
> On 2026-09-23, the maintainer explicitly approved the coordinated
> SPEC-008/SPEC-015 render-operation capacity amendment for the complete
> admitted 96-byte diagnostic. All four presets now reserve 145 ordinary and
> 150 combined render/sink operations. The approved diagnostic contract still
> requires full text without truncation; the fixed hierarchy's 12-background,
> 128-line, five-stroke bound leaves five combined-operation slots of margin.
>
> On 2026-09-23, the maintainer authorized further Specification amendments
> for T6.8. The Static target stores each of the 32 compact facts in a
> 112-byte typed slot so an acquisition failure retains its full 96-byte
> diagnostic. Each of its two admission regions is 3,840 bytes, comprising
> 3,584 fact bytes and 256 bytes of metadata and separately sequenced fact
> reserve. These physical storage sizes implement the unchanged capacities
> and ordered-admission contract below.
>
> **2026-09-27 approved target amendment:** The maintainer explicitly approved
> replacing the nRF52840 display target with the physically connected
> `KMRTM24024-SPI` direct-SPI TFT, initially in portrait 240 x 320,
> coordinated with SPEC-004,
> SPEC-014, and SPEC-015. The revised fixture below is authoritative for
> implementation. Existing 480 x 320 evidence remains historical and does
> not establish conformance for the replacement target.
>
> **2026-09-27 approved landscape correction:** Connected output showed the
> portrait image mirrored and left an unpainted band. The maintainer requested
> horizontal orientation. The nRF logical fixture below is now 320 x 240,
> with a 320 x 4 RGB565 region, 640-byte rows, and 2,560-byte raster,
> payload, and in-flight bounds. Controller scan direction and touch
> calibration require connected verification.

## RFC-014 runtime amendment

Amendment map and review: [RFC-014 specification review](../iterations/iteration-003-review/rfc-014-spec-amendment-review.md).

**Approved contract under ADR-035/036/037; ADR-034 is unchanged.** This section
amends presentation access, runtime derivation and model ownership. Domain value
semantics, source/repository/admission behavior, five-second retention, actions,
errors, dimensions, text and loaded-workload requirements below remain. Historical
closure-based Canvas examples and full-capture presentation arguments are replaced
by the protocol/selection contract here, not by a new application behavior.

### Presentation and model contract

The analyzer's root, header, controls, status, ruler, waveform panel and channel
rows MUST derive their graph from the actual portable declaration and current
bound model. Generated topology/expanded graph files cannot feed production.
Finite schema/field witnesses, font resources and access lowering are permitted.
Authored framework imports remain GiftUI, with existing Domain imports allowed;
Runtime/backend/platform selection remains in target hosting.

Generated schema exposes typed AcquisitionState, visible window, bounded
SignalAnalyzerDiagnostic, capture count/revision/baselines and checked transition
reads. Pure `visibleRange`, `currentLevel`, `startingLevel`, trace-point-count and
trace helpers preserve the existing source order, short-circuit behavior and
boundary algorithms. Services and commands are absent from read facades. Start,
Stop, Clear and window changes enter the existing host-owned mutation/action route.

Introduce an owned, bounded `SignalCaptureSelection` in generated Presentation,
containing `_GiftUIModelKey<AnalyzerSchema>`; channel/window/range inputs remain
owned child/Canvas values. Its initializer is supplied only by validated generated
model access. It owns no capture or model ticket and resolves only through the
current frame's scoped read for that exact key. `CaptureRead<D>` exposes baseline,
count and `transition(at:) throws(_GiftUIAccessFailure)` with bounds checks.
A selection is attempt-local; it cannot be retained as an application snapshot.

`SignalCapture` in Domain remains an independent immutable owned value. Public
capture publications, admission facts and replay retain their existing semantics;
this amendment does not turn them into borrowed aliases. Only internal
presentation helper/child/Canvas parameters migrate from full capture values to
selection or scoped read facades. An explicit full owned export requires an
accounted destination outside body/draw; it does not claim another bank in the
selected production frame path. No graph/body/Canvas value copies 404 records.

Use concrete Canvas types with SPEC-012's `draw(in:context:)` authoring contract.
Each carries its exact model selection and bounded values. Protocol invocation
uses post-layout local bounds and scoped capture reads; the same independent
waveform, diagnostic, disabled-state and pixel oracles remain required.

The analyzer configures two metadata slots and ONE model-capture entitlement.
An installed empty model reserves it. Independent host caches/owners must use
bounded tickets; replacing an installed populated model with an inert empty seed
requires explicit transfer of its final ticket under SPEC-010. Retained previous
owners and a second populated candidate force precommit refusal. No fourth bank,
heap/COW/sharing fallback, source/admission borrowing or owner revocation is allowed.
Committed replacement is preserved if subsequent drawing fails.

All capture writes preserve revision/error/order semantics by preflight followed
by non-failing commit. Reading frame data excludes model mutation, not source
acquisition: external source facts continue through the existing bounded admission
owner. Three transition banks remain exactly 19,392 bytes at 404 × 16 bytes each.
Counter-only storage is independent and never reserves analyzer buffers.

### Workload and migration acceptance

Keep 126 structural identities, 98 layout/render scopes, 404 transitions, the
five-second inclusive horizon, four baselines and replay/Clear behavior. Full
resource audits include newly introduced metadata, ownership and record pools;
they cannot subtract them from source/admission capacity. Keep the 30-second,
80-events/second workload, 2,404 delivered facts including initial levels, revision
2,404 and final retained 25–30 second window of 404 transitions. Delivery and
retention counts remain distinct. Frame target stays 250 milliseconds; the known
4 MHz transport limitation is not waived by this amendment.

The existing production path stays until the approved amended contracts and
migration acceptance pass. Source inventory must cover every analyzer route in
RFC-014's typed-access contract, including diagnostic optional/default text,
window predicates, nested helpers and compound capture mutations. Hand-written
fixture lowering is not evidence of full application support.

- [ ] **SA-RD-001:** The complete analyzer source inventory compiles through actual
  lowering on macOS Dynamic/Static, ARMv6 Dynamic and Embedded Static without
  generated topology inputs, target offsets or Runtime imports in Presentation.
- [ ] **SA-RD-002:** Independent source/action/capture/waveform/pixel oracles match
  the baseline, including full diagnostics, window boundaries, replay/Clear,
  short-circuit/helper order, no-op reports and stale action/model selection.
- [ ] **SA-RD-003:** Real host owners exercise empty entitlement, retained-owner
  and second-populated refusal, successful final-ticket transfer, failed attach,
  later draw failure and teardown without data loss or leaked owners/banks.
- [ ] **SA-RD-004:** Complete four-configuration resource/conformance evidence
  proves preserved logical limits, all three bank roles, lifetime safety and
  Static zero heap. Connected workload evidence remains separately identified
  and required; hardware-free fixtures do not mark timing or hardware criteria met.

## Summary

This Specification defines the portable application contract for GiftUI's
four-channel low-frequency digital Signal Analyzer. It covers the analyzer's
domain values, acquisition and observation behavior, bounded transition
capture, presentation state, fixed view hierarchy, waveform semantics,
bounded Presentation-fact admission, observable-model ownership, target-host
obligations, SPEC-003-normalized failure handling, resource bounds, and
conformance evidence across the four MVP configurations.

The Specification adapts the completed macOS investigation into the governed
GiftUI lifecycle. The investigation remains implementation evidence, not
authority. Where it depends on desktop-only mechanisms such as SwiftUI,
Observation, `MainActor`, `Task`, or `ContinuousClock`, this contract specifies
portable behavior instead of preserving those mechanisms.

This Specification assumes GiftUI provides the complete client-facing MVP
surface defined by `docs/iterations/iteration-001-mvp.md`, including observable state-driven
invalidation and the Canvas/path/stroke operations needed by the waveform. It
does not define or approve those framework contracts.

## Scope

This Specification covers:

- four fixed digital channels, `CH1` through `CH4`;
- digital transition values and a bounded five-second capture;
- idle, running, stopped, and failed acquisition states;
- start, stop, restart, and clear behavior;
- one capture sink and one acquisition-state sink;
- one target-composed Presentation admission adapter connecting those sinks to
  GiftUI's logically distinct mutation domain;
- bounded immutable capture, acquisition-state, and operational-failure facts;
- total normalization of analyzer producer conditions into SPEC-003 outcomes
  before any target-composition policy decision;
- deterministic synthetic signal generation for development and tests;
- a portable Presentation state model and GiftUI view hierarchy;
- selectable 1-, 2-, and 5-second visible windows;
- a time ruler, grid, and four data-driven digital traces;
- a 250-millisecond display refresh interval;
- dynamic and static application realizations;
- target-host composition for macOS, Raspberry Pi/Linux, and nRF52840;
- conformance, resource, platform, and connected-hardware evidence.

The contract applies to these MVP configurations:

| Platform | Profile | Required role |
| --- | --- | --- |
| macOS | Dynamic | Primary development and behavioral reference |
| macOS | Static | Static-composition and runtime constraint validation |
| Raspberry Pi/Linux | Dynamic | Linux, framebuffer, display, and input validation |
| nRF52840/TFT | Static | Embedded Swift, fixed-capacity, display, and resource validation |

Both macOS configurations target macOS 26.0 or later, as specified by the
approved deployment-minimum amendment in [SPEC-015](spec-015-host-configuration.md).
macOS 15 deployment support is no longer part of the package contract.

Exact colors, typography, pixel dimensions, decorative styling, host window
chrome, and hardware signal acquisition are outside the normative visual
contract unless a requirement below states otherwise.

## Goals

- Provide one coherent application that exercises GiftUI composition, layout,
  rendering, state invalidation, interaction, disabled state, and drawing.
- Preserve substantially shared portable Presentation code across all MVP
  configurations.
- Keep Domain independent of UI, renderer, platform, clock, and hardware
  facilities.
- Preserve deterministic, serialized acquisition behavior across dynamic and
  static profiles.
- Keep observable ViewModel mutation inside GiftUI's sealed mutation phase and
  make cross-domain capacity and refusal explicit.
- Bound transition history for embedded execution without losing the level at
  the retained window's lower bound.
- Make every application behavior and MVP validation claim measurable.

## Non-goals

- Define any GiftUI client API, observation implementation, Canvas
  implementation, runtime architecture, renderer, or backend contract.
- Require SwiftUI source compatibility or identical platform hosting code.
- Provide hardware GPIO acquisition, protocol decoding, triggering,
  measurements, cursors, persistence, export, or capture playback.
- Support analog values, arbitrary channel counts, runtime channel
  configuration, or input signals above 10 Hz per channel.
- Support multiple capture or state observers, callback fan-out, background
  domain processing, or general asynchronous streams.
- Define GiftUI's reusable observable-state API, runtime cycle API, or generic
  failure API; this contract defines only the Signal Analyzer's required
  source shape, capacities, facts, adapter, and observable behavior.
- Require a rendered frame for every acquired transition.
- Set aggressive RAM, stack, binary-size, or rendering optimization targets
  beyond the explicit capacity and viable-execution requirements below.

## Dependencies

### Lifecycle dependencies

- [PROPOSAL-002](../proposals/proposal-002-signal-analyzer-reference-application.md)
  defines the accepted application problem.
- [RFC-001](../rfcs/rfc-001-signal-analyzer-application-architecture.md)
  preserves the approved application design and its post-approval authority
  update.
- [RFC-008](../rfcs/rfc-008-observable-reference-state-architecture.md)
  defines the approved observable-state and Presentation-admission design.
- ADR-001, ADR-034, ADR-004, ADR-011, ADR-014 through ADR-016, ADR-024 through
  ADR-031, and ADR-033 are the accepted governing decisions. ADR-002 and
  ADR-013 are superseded.
- Approved SPEC-002 through SPEC-015 own the reusable Foundation, failure,
  capability, text, declarative, layout, rendering, execution, observable,
  interaction, Drawing, profile, backend, and host-configuration contracts.
  This Specification consumes those contracts and owns only the fixed Signal
  Analyzer application values, workload, behavior, wiring requirements, and
  end-to-end evidence.

### GiftUI dependencies

Every claimed configuration MUST provide the complete Rank 0–2 and waveform
drawing surface from [GiftUI MVP Scope](../iterations/iteration-001-mvp.md). This includes the
view model, fixed child composition, custom views, modifier chaining, stacks,
spacer, spacing, alignment, padding, frame constraints, text, opaque RGB color,
foreground styling, rectangular backgrounds, buttons, disabled state,
observable state invalidation, Canvas, path construction, line stroking,
stroke style, and drawing geometry.

These GiftUI features are external dependencies. Their absence makes a target
configuration nonconforming; the analyzer MUST NOT replace them with
target-specific presentation code or silently omit required behavior.

### Target dependencies

Each target host MUST provide:

- one serialized application executor;
- one GiftUI serialized mutation domain and cycle driver logically distinct
  from the application executor;
- the bounded Signal Analyzer fact-admission storage and wake integration
  specified below;
- monotonic time and timer-scheduling capabilities;
- a GiftUI runtime appropriate to the selected dynamic or static profile;
- a renderer, display surface, and input integration;
- a concrete signal data source;
- the composition wiring needed to construct one analyzer object graph.

The host integration that consumes analyzer failures MUST import
`GiftUIFailureCore`. Analyzer-local producer results remain owned by this
Specification, but no local rejection or runtime-condition enum is a policy
input or a competing failure vocabulary.

The portable Domain and Presentation use `Swift.Duration` values. They MUST
NOT read a platform clock or schedule timers directly.

## Related ADRs

- [ADR-001](../adrs/adr-001-signal-analyzer-application-boundaries.md)
  governs Domain, Data, Presentation, and target-host ownership plus inward
  dependency direction.
- [ADR-034](../adrs/adr-034-five-second-transition-capture.md)
  governs transition storage, the 80-event-per-second bound, minimum capacity,
  oldest-first eviction, and per-channel baseline preservation.
- [ADR-004](../adrs/adr-004-portable-fixed-signal-analyzer-presentation.md)
  governs the shared fixed hierarchy, Presentation-owned visible range,
  250-millisecond refresh interval, target-specific host boundary, and assumed
  GiftUI MVP client surface.
- [ADR-011](../adrs/adr-011-serialized-run-cycle-and-publication.md)
  governs sealed ordered admission, at-most-once fact and action application,
  freeze, dirty rederivation, and complete semantic publication.
- [ADR-014](../adrs/adr-014-bounded-cross-layer-outcomes.md) and
  [ADR-015](../adrs/adr-015-layered-failure-disposition.md) govern bounded
  condition meaning, containment, mandatory coordinator behavior, and the
  residual target-policy seam.
- [ADR-016](../adrs/adr-016-non-authoritative-diagnostics.md) keeps diagnostic
  projection outside mutation, wake, and correctness paths.
- [ADR-024](../adrs/adr-024-structurally-owned-observable-reference-state.md)
  governs structural ownership, identity, replacement, and removal of the
  observable presentation model.
- [ADR-025](../adrs/adr-025-coarse-model-owned-observable-invalidation.md)
  governs synchronous model-owned change reporting and coarse invalidation.
- [ADR-026](../adrs/adr-026-profile-equivalent-bounded-observable-state.md)
  governs equivalent bounded observable-state realization across profiles.
- [ADR-027](../adrs/adr-027-bounded-presentation-fact-admission.md)
  governs synchronous application delivery through bounded immutable fact
  admission into GiftUI's distinct mutation domain and supersedes ADR-002.
- [ADR-028](../adrs/adr-028-post-layout-canvas-derivation-and-cycle-local-plan.md),
  [ADR-029](../adrs/adr-029-scoped-transient-path-snapshot-semantics.md),
  [ADR-030](../adrs/adr-030-canonical-normalized-straight-line-stroke-operation.md),
  and [ADR-031](../adrs/adr-031-bounded-canvas-failure-and-startup-gate-integration.md)
  govern post-layout waveform derivation, scoped Path snapshotting, canonical
  stroke lowering, bounded failure, and the independent Drawing and
  `rasterPresentation` startup gates.
- [ADR-033](../adrs/adr-033-bounded-application-actions-and-model-target-dispatch.md)
  governs the finite typed Button action domain, target-composed handler,
  current-model borrowing, and cancellation when model replacement changes an
  in-flight action's target generation.

## Terminology

- **Application executor:** The serialized execution context on which source
  delivery, repository mutation, sink callbacks, and use cases run to
  completion. It does not own observable ViewModel mutation.
- **GiftUI mutation domain:** The non-suspending serialized phase that seals
  admitted work, applies each admitted fact or action at most once, mutates the
  ViewModel, coalesces change reports, freezes state, and publishes a complete
  semantic revision.
- **Presentation admission adapter:** The target-composed object installed as
  the repository's capture and acquisition-state sinks. It converts each
  synchronous publication into a bounded immutable Presentation fact and
  submits it without mutating the ViewModel.
- **Presentation fact:** A bounded immutable capture snapshot, capture
  mutation, acquisition-state replacement, or operational-failure value that
  may mutate the ViewModel only after GiftUI admits and applies it.
- **Admission outcome:** The bounded result returned synchronously by the
  adapter: accepted with a sequence number, or rejected with a stable
  capacity, availability, or sequence-exhaustion condition.
- **Normalized analyzer outcome:** The `GiftUIOutcome<Void>` constructed from
  an analyzer-local rejection or runtime condition according to the total
  tables in Error Handling. It is the only outcome form a coordinator or
  target-composition policy may consume.
- **Semantic analyzer diagnostic:** `SignalAnalyzerDiagnostic`, a bounded
  correctness-bearing Domain value used for acquisition failure and visible
  error state. It is not a SPEC-003 diagnostic projection.
- **Diagnostic projection:** An optional, non-authoritative
  `GiftUIDiagnosticRecord` derived only after the normalized outcome has
  propagated or authoritative health/semantic state has committed.
- **Observable registration:** The single live model-owned change endpoint
  associated with the root ViewModel's runtime-owned `@State` location.
- **Acquisition session:** The period beginning with the first successful
  `start` and continuing across stop/restart until the object graph is
  destroyed. Its monotonic source time does not run while a pausable mock
  source is stopped.
- **Capture epoch:** The time origin of the currently retained capture. Initial
  construction and each `clear` begin a new capture epoch at duration zero.
- **Transition:** A channel event that records the resulting digital level. A
  source transition timestamp is elapsed acquisition-session time; a retained
  capture transition is rebased to elapsed time within the current capture
  epoch.
- **Capture duration:** The greatest accepted transition timestamp in the
  current capture epoch, or zero when no transition has been accepted.
- **Retained lower bound:** The earliest time represented by the current
  capture after time trimming or capacity eviction.
- **Baseline level:** The digital level of a channel at the retained lower
  bound, used when the transition that established the level is no longer
  retained.
- **Visible range:** The Presentation-selected time interval rendered in the
  waveform panel.
- **Display refresh interval:** The nominal 250-millisecond interval between
  analyzer frame computations; application publication and fact admission may
  occur more frequently.

## Public Contract

The analyzer MUST present one screen containing:

- the title `DIGITAL SIGNAL ANALYZER`;
- the subtitle `Four-channel acquisition`;
- acquisition state represented by the recording toggle letter;
- a time ruler;
- four explicit rows named `CH1`, `CH2`, `CH3`, and `CH4`;
- a visible HIGH or LOW label for every channel;
- a time grid and a data-driven digital trace for every channel;
- one square recording toggle in the upper-right corner, showing `R` while running and `S` otherwise;
- square minus and plus controls above the channel-label and state-label columns;
- acquisition error text when startup or source processing fails.

The user-visible behavior MUST satisfy these rules:

- Start begins or resumes progressive transition acquisition.
- The recording toggle dispatches Stop while running and Start otherwise.
- Stop pauses an active acquisition.
- Clear empties retained history and resets capture time without changing the
  acquisition state.
- Minus selects the adjacent shorter window and Plus the adjacent longer window
  in the ordered sequence `1 s`, `2 s`, `5 s`. Selection changes the rendered range
  immediately. Minus is disabled at `1 s`; Plus is disabled at `5 s`.
- The three visible controls MUST have opaque fills, rectangular borders, and
  square hit bounds at least 44 logical pixels wide and high.
- Clear remains an application operation for tests and integrations, without
  a visible button.
- State and capture changes invalidate the portable Presentation through
  GiftUI's provided observation mechanism.
- The screen need not render more than once every 250 milliseconds, but the
  next produced frame MUST reflect every Presentation fact and semantic action
  applied before that frame's semantic derivation begins.
- Successful repository delivery means that the admission adapter accepted a
  fact for later ordered application; it MUST NOT imply that observable
  Presentation state already changed.
- Exact styling MAY differ across backends, but required text, controls,
  disabled behavior, grid, and trace semantics MUST remain equivalent.

## Module Contract

### SignalAnalyzerDomain

Domain MUST own:

- channel, level, transition, capture, and acquisition-state values;
- capture and acquisition-state sink contracts;
- the acquisition repository contract;
- observation, start, stop, and clear use cases.

Domain MUST NOT import or depend on Presentation, Data, GiftUI, SwiftUI,
rendering backends, platform hosts, display or input drivers, GPIO, clocks,
schedulers, or hardware APIs.

### SignalAnalyzerData

Data MUST own:

- the transition sink and signal-source contracts;
- deterministic mock signal generation;
- the default acquisition repository;
- transition validation, ordering, epoch rebasing, retention, baselines,
  capacity handling, and capture publication.

Data MUST depend on Domain only and MUST NOT depend on Presentation or a UI
framework.

### SignalAnalyzerPresentation

Presentation MUST own:

- `VisibleTimeWindow`;
- `SignalAnalyzerViewState` and `SignalAnalyzerViewModel`;
- `SignalAnalyzerPresentationFact`, capture-mutation values, admission
  outcomes, and the repository-sink admission adapter declarations;
- visible-range calculation;
- the fixed GiftUI hierarchy;
- time ruler, channel labels, control state, grid, and waveform construction.

Presentation MAY depend on Domain, `GiftUIFailureCore`, and the provided GiftUI
client surface. It MUST NOT depend on concrete Data types, platform hosts,
clocks, schedulers, GPIO, renderers, or display hardware. The dependency on
`GiftUIFailureCore` carries normalized outcome values only; policy
implementation and optional diagnostic projection remain downstream at the
target host.

The ViewModel MUST NOT implement either repository sink contract. The
Presentation admission adapter MUST implement both sink contracts, but it
MUST NOT own, borrow, observe, or directly mutate the ViewModel. It MAY depend
only on Domain values and the bounded fact-submission endpoint supplied at
target composition.

### Target host

The host MUST be the only composition root. It MUST construct exactly one
concrete source, repository, use-case set, Presentation admission adapter,
ViewModel, observable state location, and root view for an analyzer instance.
It MUST install the adapter as both repository sinks on the application
executor before starting acquisition. It MUST supply the application-executor
entry contract, GiftUI mutation domain, fact admission, runtime, backend,
display, input, clock, scheduler, wake path, and target-specific hardware
integration.

The host MUST start and stop repository observation explicitly. View
construction, `@State` materialization, body evaluation, and structural
removal MUST NOT call the observation use cases. A host MAY realize both
logical serialization domains on one thread or cooperative loop, but MUST
preserve admission, sealing, mutation-phase ownership, and bounded outcomes.

Dynamic implementations MAY realize the logical responsibilities as separate
SwiftPM targets and use reference/existential wiring. Static implementations
MAY use generated or typed wiring and flatten packaging. Both MUST preserve
the ownership and dependency rules above.

## Types / APIs

The declarations below specify logical names, values, and operation semantics.
Concrete static wiring MAY replace existential or reference-storage mechanics,
but it MUST preserve the same portable call behavior and values.

Analyzer declarations are package-visible by default. This Specification does
not create a public reusable-library API. A target's executable entry point MAY
use the visibility required by its toolchain without widening Domain, Data, or
Presentation contracts.

### Domain values

```swift
struct SignalChannelID: Hashable, Sendable {
    let rawValue: Int
}

struct SignalChannel: Identifiable, Equatable, Sendable {
    let id: SignalChannelID
    let name: String
}

enum DigitalLevel: Equatable, Sendable {
    case low
    case high
}

struct SignalAnalyzerDiagnostic: Equatable, Sendable {
    static let maximumUTF8ByteCount: UInt16
    var utf8ByteCount: UInt16 { get }

    init?<Source: Collection>(exactUTF8 source: Source)
        where Source.Element == UInt8

    static func truncating<Source: Collection>(utf8 source: Source)
        -> SignalAnalyzerDiagnosticConstruction
        where Source.Element == UInt8

    func withUTF8<Result>(
        _ body: (UnsafeBufferPointer<UInt8>) throws -> Result
    ) rethrows -> Result
}

enum SignalAnalyzerDiagnosticConstruction: Equatable, Sendable {
    case exact(SignalAnalyzerDiagnostic)
    case truncated(SignalAnalyzerDiagnostic)
    case invalidUTF8
}

struct SignalTransition: Equatable, Sendable {
    let channelID: SignalChannelID
    let timestamp: Duration
    let level: DigitalLevel
}

enum AcquisitionState: Equatable, Sendable {
    case idle
    case running
    case stopped
    case failed(SignalAnalyzerDiagnostic)
}

enum SignalAnalyzerRepositoryCondition: UInt8, Equatable, Sendable {
    case captureRevisionExhausted
}
```

`maximumUTF8ByteCount` is exactly `96`. `init(exactUTF8:)` succeeds only for
well-formed UTF-8 of at most 96 bytes. `truncating(utf8:)` returns `.exact` for
well-formed input at or below the bound, `.truncated` with the longest prefix
of at most 96 bytes ending at a Unicode-scalar boundary for longer well-formed
input, and `.invalidUTF8` for malformed input. It MUST NOT repair or normalize
the scalar sequence. `withUTF8` calls its body exactly once with the retained
bytes, and the borrow ends on return. Empty input is representable, but every
failure path that requires visible error text MUST construct a nonempty value.

Dynamic profiles MAY use bounded retained storage internally. Static profiles
MUST use inline or caller-supplied bounded storage. Neither profile may
allocate as a correctness requirement to construct, copy, transport, borrow,
or compare this value. Exact and truncating fixtures MUST cover empty, 96-byte,
97-byte, one- through four-byte scalar boundaries, malformed UTF-8, and input
whose next scalar would straddle the 96-byte limit.

`SignalAnalyzerDiagnostic` is semantic application data. Its presence may set
`AcquisitionState.failed`, populate `SignalAnalyzerViewState.errorMessage`, and
therefore change published UI state. It MUST be admitted, ordered, retained,
and tested independently of SPEC-003 diagnostic selection, buffering, or sink
delivery. It MUST NOT be represented by, reconstructed from, or conditionally
omitted with `GiftUIDiagnosticRecord`. A target MAY optionally project a
normalized analyzer outcome after correctness-relevant propagation, but that
projection MUST NOT create, remove, or alter this value or any policy input.

`SignalAnalyzerPresentation` MUST provide this total projection without adding
a dependency from Domain to GiftUI:

```swift
extension SignalAnalyzerDiagnostic {
    var boundedText: BoundedText { get }
}
```

`boundedText` MUST preserve exactly the diagnostic's UTF-8 bytes. Its
construction is total because both values have the same 96-byte bound and the
diagnostic invariant proves well-formed UTF-8; a failed internal conversion is
an `invariantViolation`, not permission to omit, replace, or truncate visible
error text.

`SignalChannel.standard` MUST contain exactly these ordered values:

| Index | Identifier | Name | Initial level |
| ---: | ---: | --- | --- |
| 0 | 1 | CH1 | low |
| 1 | 2 | CH2 | low |
| 2 | 3 | CH3 | low |
| 3 | 4 | CH4 | low |

`SignalChannelID` values outside `1...4` are invalid for this application.
Transition timestamps MUST be nonnegative. A transition delivered by a source
uses acquisition-session elapsed time. A transition exposed by
`SignalCapture.transitions` uses capture-epoch elapsed time after repository
rebasing.

### Capture value

`SignalCapture` MUST expose these semantics regardless of its concrete dynamic
or static storage representation:

```swift
struct SignalCapture: Equatable, Sendable {
    let channels: /* ordered collection of SignalChannel */
    let transitions: /* chronological collection of SignalTransition */
    let duration: Duration
    let retainedLowerBound: Duration

    func baselineLevel(for channelID: SignalChannelID) -> DigitalLevel
    static func empty() -> SignalCapture
}
```

The capture invariants are:

- `channels` equals `SignalChannel.standard` in standard order.
- `transitions` are ordered by timestamp and then stable arrival order.
- Every transition timestamp is in
  `retainedLowerBound...duration`.
- `duration >= retainedLowerBound >= .zero`.
- `baselineLevel(for:)` returns the level at `retainedLowerBound` before any
  retained transition strictly after that bound is applied.
- `empty()` has standard channels, no transitions, zero duration, zero retained
  lower bound, and low baseline levels.

### Capture publication values

The repository MUST publish a complete current snapshot, an exact bounded
mutation that transforms the preceding published revision into the current
capture, or the one terminal capture-path failure defined below:

```swift
struct SignalChannelLevels: Equatable, Sendable {
    let ch1: DigitalLevel
    let ch2: DigitalLevel
    let ch3: DigitalLevel
    let ch4: DigitalLevel
}

enum SignalCaptureChange: Equatable, Sendable {
    case insertAndTrim(
        baseRevision: UInt32,
        insertionIndex: UInt16,
        transition: SignalTransition,
        evictedPrefixCount: UInt16,
        duration: Duration,
        retainedLowerBound: Duration,
        baselines: SignalChannelLevels
    )
    case reset(
        baseRevision: UInt32,
        baselines: SignalChannelLevels
    )
}

enum SignalCapturePublication: Equatable, Sendable {
    case snapshot(revision: UInt32, capture: SignalCapture)
    case mutation(revision: UInt32, change: SignalCaptureChange)
    case terminalFailure(
        condition: SignalAnalyzerRepositoryCondition,
        diagnostic: SignalAnalyzerDiagnostic
    )
}

enum SignalSinkDeliveryRejection: UInt8, Equatable, Sendable {
    case snapshotCapacityExhausted
    case factCapacityExhausted
    case runtimeUnavailable
    case sequenceExhausted
}

enum SignalSinkDeliveryOutcome: Equatable, Sendable {
    case accepted(sequence: UInt32)
    case rejected(SignalSinkDeliveryRejection)
}
```

Revision zero identifies the initial empty capture. Each accepted transition
and each Clear MUST increment the revision exactly once. Revision arithmetic
MUST NOT wrap; attempting to advance `UInt32.max` is a terminal application
failure that stops acquisition and requires a fresh analyzer object graph.
Before any capture mutation at `UInt32.max`, the repository MUST reject the
transition or Clear without changing the capture, stop the source if active,
set its current acquisition state to failed with a nonempty bounded
diagnostic, and synchronously deliver `captureRevisionExhausted` to the
capture sink as one `.terminalFailure` publication. That case carries no new
capture revision, is admitted only through the reserved operational-failure
slot, and MUST occur for no other producer condition. That one callback is the
publication of the failure transition; the repository MUST NOT additionally
invoke the ordinary acquisition-state sink for the same transition. A later
observation start may replay the current failed acquisition state, but Start,
Clear, and source delivery MUST remain unavailable on that object graph. The
host MUST quiesce and reconstruct the complete analyzer graph before
acquisition can resume.

For `insertAndTrim`, `baseRevision` MUST equal the preceding publication's
revision. Applying the change first inserts `transition` at `insertionIndex`
in the preceding capture and then removes `evictedPrefixCount` entries from
the resulting prefix before replacing duration, lower bound, and all four
baselines. This ordering permits the newly inserted transition itself to be
evicted under capacity pressure. The result is the repository's current
capture at the publication revision. Both counts MUST be at most 404.
`reset` replaces the capture with no transitions,
zero duration and lower bound, and the supplied baselines. `.snapshot`
publication is required for immediate current-value delivery when observation
starts or restarts. Ordinary accepted transitions and Clear MUST use
`.mutation` publication so the static path does not copy a complete
404-entry capture per event.

### Sink and repository contract

```swift
protocol SignalCaptureSink {
    func receive(_ publication: SignalCapturePublication)
        -> SignalSinkDeliveryOutcome
}

protocol AcquisitionStateSink {
    func receive(_ state: AcquisitionState) -> SignalSinkDeliveryOutcome
}

protocol SignalAcquisitionRepository {
    func startObservingCapture(sink: some SignalCaptureSink)
    func stopObservingCapture()
    func startObservingAcquisitionState(sink: some AcquisitionStateSink)
    func stopObservingAcquisitionState()
    func start() throws
    func stop()
    func clear()
}
```

All operations MUST execute on the application executor. The repository MUST
support exactly one sink of each kind. A new sink replaces the previous sink
and immediately receives the current value before registration returns. The
capture callback MUST use a `.snapshot` publication. Each callback MUST return
the admission adapter's bounded outcome before registration or publication
continues.
Stopping observation detaches the sink before returning.

An implementation MUST NOT keep a dynamic application graph alive solely
through observation. Dynamic implementations SHOULD use weak sink ownership;
static implementations MAY use explicit lifetime wiring. Once a sink is gone
or detached, it MUST receive no later callback.

### Source contract

```swift
protocol SignalTransitionSink {
    func receive(_ transition: SignalTransition)
}

protocol SignalDataSource {
    func start(sink: some SignalTransitionSink) throws
    func stop()
}
```

`start` MUST install the sink and begin or resume event production. Repeated
`start` while active MUST be an idempotent no-op. `stop` MUST halt later
delivery before returning; repeated `stop` while inactive MUST be a no-op.
Delivery MUST be synchronous on the application executor and monotonically
nondecreasing by source timestamp. A source using interrupts, polling, or a
runtime task MUST adapt those mechanisms before entering this contract.

### Use cases

The Domain MUST expose logical use cases equivalent to:

```swift
struct ObserveSignalCaptureUseCase {
    func start(sink: some SignalCaptureSink)
    func stop()
}

struct ObserveAcquisitionStateUseCase {
    func start(sink: some AcquisitionStateSink)
    func stop()
}

struct StartSignalAcquisitionUseCase { func execute() throws }
struct StopSignalAcquisitionUseCase { func execute() }
struct ClearSignalCaptureUseCase { func execute() }
```

Each use case MUST delegate synchronously to its injected repository and MUST
add no platform, UI, timing, buffering, or concurrency behavior.

### Presentation values

```swift
enum VisibleTimeWindow: Equatable, Sendable {
    case oneSecond
    case twoSeconds
    case fiveSeconds

    var duration: Duration { get }
}

struct SignalAnalyzerViewState: Equatable, Sendable {
    var acquisitionState: AcquisitionState
    var capture: SignalCapture
    var visibleWindow: VisibleTimeWindow
    var errorMessage: SignalAnalyzerDiagnostic?
}

enum SignalAnalyzerAction: UInt16, GiftUIAction {
    case start = 0
    case stop = 1
    case clear = 2
    case selectOneSecond = 3
    case selectTwoSeconds = 4
    case selectFiveSeconds = 5
}

struct SignalAnalyzerActionHandler: GiftUIActionHandler {
    typealias Action = SignalAnalyzerAction
    typealias Model = SignalAnalyzerViewModel

    mutating func handle(
        _ action: SignalAnalyzerAction,
        model: borrowing SignalAnalyzerViewModel
    )
}

enum SignalAnalyzerPresentationFact: Equatable, Sendable {
    case captureSnapshot(revision: UInt32, capture: SignalCapture)
    case captureMutation(revision: UInt32, change: SignalCaptureChange)
    case acquisitionState(AcquisitionState)
    case operationalFailure(SignalAnalyzerOperationalFailure)
}

struct SignalAnalyzerOperationalFailure: Equatable, Sendable {
    let failure: GiftUIFailureFact
    let diagnostic: SignalAnalyzerDiagnostic
}

enum SignalAnalyzerObservationStartOutcome: Equatable, Sendable {
    case started(captureSequence: UInt32, stateSequence: UInt32)
    case alreadyStarted
    case rejected(SignalSinkDeliveryRejection)
}

enum SignalAnalyzerResidualPolicyContext: UInt8, Equatable, Sendable {
    case observationStart
    case activeDelivery
    case initialModelAttachment
    case modelReplacement
    case modelChangeReport
    case captureFactApplication
}

protocol SignalAnalyzerFactAdmission {
    func submit(_ fact: SignalAnalyzerPresentationFact)
        -> SignalSinkDeliveryOutcome
}
```

The duration mapping MUST be exactly 1, 2, and 5 seconds. Initial view state
MUST be idle, empty capture, two-second window, and no error.
The action handler MUST use one total switch: `.start`, `.stop`, and `.clear`
call the corresponding ViewModel intent; the three selection cases call
`visibleDurationChanged` with their exact `VisibleTimeWindow`. It MUST perform
no other mutation, retain no model, and provide no default or unknown-action
fallback.
`SignalAnalyzerOperationalFailure` stores the normalized
`GiftUIFailureFact`, not a `GiftUIOutcome<Void>`, so `.success` and
`.operational` are structurally unrepresentable. Applying the Presentation
fact is equivalent to consuming `GiftUIOutcome<Void>.failure(failure)` with
the same diagnostic. No initializer, decoder, or generated specialization may
construct this value without both fields.

`SignalAnalyzerPresentationAdmissionAdapter` MUST:

- implement `SignalCaptureSink` and `AcquisitionStateSink`;
- own the two observation use cases and idempotent `startObserving()` and
  `stopObserving()` operations;
- receive one target-supplied `SignalAnalyzerFactAdmission` endpoint;
- convert `.snapshot` publications to `captureSnapshot`, `.mutation`
  publications to `captureMutation`, and state callbacks to
  `acquisitionState`;
- normalize `.terminalFailure` through the exact table below and submit one
  reserved `operationalFailure` fact;
- submit exactly one fact per callback and return the submission outcome;
- never attach a GiftUI observable registration, retain the ViewModel, mutate
  Presentation state, or use the model as admission storage; and
- report a rejection to the target-composed owner adapter, which MUST preserve
  the local rejection, normalize it to `GiftUIOutcome<Void>`, apply mandatory
  coordinator effects, and only then invoke residual policy when the tables in
  Error Handling leave a product choice.

The adapter MUST NOT send `SignalSinkDeliveryRejection` directly to a policy.
Every concrete analyzer residual policy MUST conform to
`GiftUIResidualFailurePolicy` with
`Context == SignalAnalyzerResidualPolicyContext` and MUST receive only a
successfully constructed `GiftUIResidualPolicyInput`. A policy seam MUST NOT
reinterpret rejection as acceptance or directly mutate the ViewModel.

`startObserving()` MUST return `SignalAnalyzerObservationStartOutcome`. It
returns `started` only after both immediate publications are accepted. If
either is rejected, the adapter MUST detach both sinks, preserve any already
accepted fact for at-most-once application, attempt the reserved operational-
failure fact, and return the original rejection. `alreadyStarted` MUST perform
no registration or publication. `stopObserving()` MUST detach both sinks
before returning and be an idempotent no-op when already stopped.

`SignalAnalyzerViewModel` MUST:

- own exactly one `SignalAnalyzerViewState` value;
- receive the Start, Stop, and Clear use cases through the target-composed
  synchronous application-executor entry contract;
- expose `startTapped`, `stopTapped`, `clearTapped`, and
  `visibleDurationChanged` intents;
- expose package-scoped fact application callable only by the GiftUI mutation
  domain;
- expose the derived visible range;
- participate in GiftUI's provided observable invalidation contract without
  requiring the portable code to own a task, clock, queue, lock, actor, or
  scheduler; and
- never implement the repository sinks or accept direct application-executor
  mutation.

### Observable state and admission configuration

Portable Presentation MUST use this source-level ownership shape in every
profile:

```swift
@ObservableStateHost
struct SignalAnalyzerView: View {
    @State private var viewModel: SignalAnalyzerViewModel
}
```

Its three portable controls MUST use qualified finite actions. The recording
control selects `SignalAnalyzerAction.stop` while running and `.start` otherwise.
Minus selects `.selectOneSecond` from either `1 s` (disabled) or `2 s`, and
`.selectTwoSeconds` from `5 s`. Plus selects `.selectTwoSeconds` from `1 s`, and
`.selectFiveSeconds` from either `2 s` or `5 s` (disabled). The finite action
codes and handler retain the existing six operations, including Clear.

No portable Button may capture `viewModel`, a use case, repository, adapter,
or closure. Target assembly MUST install exactly one
`SignalAnalyzerActionHandler` and bind it to this one root state location.

The assembled analyzer MUST configure exactly one observable state location,
one active model registration, one dirty bit, one live bit, and capacity for
one transient replacement registration. The fixed root MUST use a generated
or runtime-provided `UInt32` structural identity and declaration-local
`UInt16` state identity. The registration token MUST contain a `UInt16` slot
and a `UInt32` generation allocated from zero upward. Generation arithmetic
MUST NOT wrap; token
exhaustion MUST reject reuse and require a fresh runtime instance.

The static profile MUST provide one address-stable generated
`SignalAnalyzerViewModel` storage location. Copying its typed handle MUST
preserve that storage identity. The location record MUST contain the structural
and declaration identities, active registration token, live/staged/dirty
flags, and type/layout discriminator. The registration record MUST contain the
owning location, generation, and bounded model change endpoint. The transient
replacement record MUST be separate from the active record so failed
replacement leaves the active association unchanged.

Static target builds MUST generate this typed storage and direct change-sink
dispatch from an immutable Signal Analyzer profile descriptor containing the
model type, structural and declaration identities, and capacities in this
section. Generation MUST be deterministic and run before Swift compilation;
the emitted Swift source MUST be inspectable build input and MUST NOT perform
runtime reflection, platform discovery, or capacity negotiation. The generated
portable model declarations belong to the `GiftUI` import surface; generated
runtime storage and dispatch remain package-scoped below that surface. Dynamic
targets MUST compile the same portable Presentation source without consuming
the static storage implementation.

The dynamic profile MAY use heap-backed lookup and retained model storage, but
MUST enforce the same configured capacities, identifier widths, one-owner
cardinality, generation exhaustion, replacement behavior, and outcomes.

The package-scoped model/runtime integration MUST be semantically equivalent
to these bounded declarations; a static build MAY generate specialized direct
calls instead of protocol existentials:

```swift
struct SignalAnalyzerRegistrationToken: Equatable, Sendable {
    let slot: UInt16
    let generation: UInt32
}

enum SignalAnalyzerAttachOutcome: UInt8, Equatable, Sendable {
    case attached
    case stateLocationCapacityExhausted
    case registrationCapacityExhausted
    case replacementStagingExhausted
    case duplicateModelOwner
    case incompatibleStateAssociation
    case identityGenerationExhausted
}

enum SignalAnalyzerChangeReportOutcome: UInt8, Equatable, Sendable {
    case dirtied
    case coalesced
    case staleRegistration
    case mutationPhaseViolationContained
    case mutationPhaseViolationSafetyNotProven
    case reentrancyViolation
    case invariantViolation
}

protocol SignalAnalyzerModelChangeSink {
    func reportChange(token: SignalAnalyzerRegistrationToken)
        -> SignalAnalyzerChangeReportOutcome
}
```

Initial attachment and replacement MUST return
`SignalAnalyzerAttachOutcome`. Detachment MUST require the exact active token
and be idempotent only for that token; any later report with it returns
`staleRegistration`. Each observable model mutator MUST hold its installed
token and synchronously call the model change sink before returning after a
change. The portable analyzer does not assign a replacement ViewModel after
initial materialization, but the configured runtime and shared conformance
fixtures MUST support the accepted atomic replacement behavior.

Fact admission MUST provide these independent fixed capacities per analyzer:

| Storage | Capacity | Contents |
| --- | ---: | --- |
| Capture snapshot slot | 1 | One complete capture of at most 404 transitions |
| Ordered compact-fact ring | 32 | Capture mutations and acquisition-state facts |
| Reserved operational-failure slot | 1 | One failure fact unavailable to ordinary traffic |

The conforming production burst is the checked `20 + 2 + 6 == 28` bound
required by SPEC-015: at most 20 transition-derived facts, the two exact
observation-start current-value facts, and at most one non-transition
repository publication per each of six admitted semantic actions in one
admission service window. The 32-slot ring therefore has four slots of fixed
margin that producers may not treat as permission to exceed their bounds. The
first accepted fact after a seal starts that half-open window. The host MUST
request a wake without synchronous runtime entry and begin the next runtime
opportunity no later than 250,000 microseconds after that fact was accepted.
Fixtures MUST admit the complete 28-fact production burst, independently admit
all 32 physical slots, reject physical fact 33 through the approved bounded
admission outcome, and reject each category excess as an incompatible host
workload; neither facts nor effects are coalesced or replayed.

Every accepted fact MUST receive a monotonically increasing nonzero `UInt32`
sequence. Snapshot, compact, and reserved slots MUST be sealed and applied in
sequence order even if their physical storage is separate. Sequence arithmetic
MUST NOT wrap. A fact arriving after cycle sealing waits for a later cycle.
The runtime MUST apply each accepted fact at most once and MUST NOT silently
replace, coalesce, or discard an accepted fact. Change reports and wake intent
MAY coalesce; the facts themselves MUST NOT.

The runtime and adapter MUST preserve these source-stable condition names in a
bounded `UInt8` representation; numeric values are build-local and MUST NOT be
persisted or treated as protocol identifiers:

```swift
enum SignalAnalyzerRuntimeCondition: UInt8 {
    case stateLocationCapacityExhausted
    case registrationCapacityExhausted
    case replacementStagingExhausted
    case duplicateModelOwner
    case incompatibleStateAssociation
    case staleRegistrationReport
    case mutationPhaseViolation
    case observableStateReentrancyViolation
    case observableStateInvariantViolation
    case captureRevisionMismatch
    case reservedFailureCapacityExhausted
    case identityGenerationExhausted
}
```

`SignalAnalyzerRepositoryCondition` and `SignalAnalyzerRuntimeCondition` are
producer catalogues, not policy or diagnostic vocabularies. An admission
rejection retains its specific `SignalSinkDeliveryRejection`; it MUST NOT be
collapsed into a generic `factAdmissionRejected` identity.

## Behavior

### Serialized delivery

Every source delivery, repository mutation, sink callback, and use-case call
MUST run to completion on the application executor. A producer MUST NOT invoke
a second sink callback before the current callback returns. The callback MUST
terminate at the Presentation admission adapter and return its admission
outcome. It MUST NOT directly or reentrantly mutate the ViewModel.

Only the GiftUI mutation domain MAY apply an accepted fact or semantic action
to the ViewModel. It MUST seal an ordered batch, apply each member at most
once, coalesce model change reports, freeze observable mutation before
derivation, and publish only a complete semantic revision. No portable Domain
or Presentation contract may require an async stream, task, queue, lock,
actor, scheduler, or cross-actor handoff.

The repository MUST publish a capture synchronously after every accepted
transition and after every clear. It MUST publish acquisition state whenever a
state transition occurs. Publication updates repository state before invoking
the sink and MUST NOT roll repository state back if fact admission rejects the
resulting callback. GiftUI MAY coalesce the resulting model change reports and
view invalidations after facts are applied.

### Repository transition processing

For every received transition, the repository MUST perform these steps in
order:

1. Validate that the channel is one of the four standard channels and that the
   timestamp is nonnegative.
2. Translate the source session timestamp into the current capture epoch.
3. Insert the transition in timestamp order; equal timestamps retain arrival
   order, and the last equal-timestamp transition determines the resulting
   level.
4. Update capture duration to the greatest accepted epoch timestamp.
5. Compute the time retention cutoff as
   `max(.zero, duration - 5 seconds)`.
6. Evict transitions older than the cutoff, updating each channel baseline
   with the last evicted level for that channel.
7. If capacity still exceeds the concrete limit, evict the oldest transition
   repeatedly, update the relevant baseline, and advance the retained lower
   bound to the last evicted timestamp.
8. Increment the capture revision and publish one `.mutation` value containing
   the exact `insertAndTrim` change that produces the new current capture.

An out-of-order transition at or after the retained lower bound MUST be
inserted stably. A transition older than the retained lower bound is outside
the representable history and MUST be dropped without changing capture data;
the implementation MUST record this occurrence in target-appropriate
diagnostic evidence. Such a drop MUST NOT crash the application.

An invalid channel or negative timestamp is a source contract violation. The
repository MUST stop the source, publish `.failed` with a nonempty diagnostic,
and reject the transition without mutating the capture.

### Capture capacity and baselines

The maximum accepted workload is four channels × 10 cycles per second × two
transitions per cycle = 80 transitions per second. Static storage MUST provide
at least 404 transition entries: 400 events at the accepted 80-event/s density
over five seconds plus four simultaneous events at the inclusive cutoff. It
MUST maintain four scalar channel baselines separately from those entries.

Time trimming and capacity eviction MUST preserve the newest representable
history. For any channel, reconstructing from its baseline and retained
transitions MUST produce the same level at every retained timestamp as the
untrimmed transition history would produce.

### Acquisition actions

`start` behavior:

- If already running, return successfully without starting another producer or
  publishing another state.
- Otherwise ask the source to start.
- If source start succeeds, publish `.running` before returning.
- If source start fails, leave the source inactive, publish `.failed(message)`,
  and throw the same failure or an error carrying the same diagnostic.

`stop` behavior:

- If not running, return without publishing a state.
- If running, stop the source, prevent later events from the stopped generation,
  then publish `.stopped` before returning.
- A later `start` resumes the acquisition session without duplicate producers
  and preserves the source's conceptual elapsed time and channel levels.

`clear` behavior:

- Remove every retained transition.
- Begin a new capture epoch with duration and retained lower bound equal to
  zero.
- Preserve each channel's current digital level as the new baseline.
- Preserve the current acquisition state and whether the source is active.
- Rebase future source timestamps to the new epoch.
- Increment the capture revision and publish one `.mutation` value containing
  the `reset` change synchronously before returning.

Before any source event has established a current level, the level is low.

### Mock source

The default mock source MUST be deterministic for a supplied seed and timing
scale and MUST emit four initial low baselines at timestamp zero on its first
start. It MUST model these patterns:

- CH1 toggles every 250 milliseconds.
- CH2 toggles every 400 milliseconds.
- CH3 repeats the interval sequence 80 ms, 80 ms, 80 ms, 1,200 ms, 75 ms,
  75 ms, and 900 ms.
- CH4 uses the 64-bit linear-congruential recurrence
  `state = state &* 6_364_136_223_846_793_005 &+ 1`, where both operations
  wrap modulo `2^64`, followed by
  `intervalMilliseconds = 180 + (state % 420)`. The supplied seed is the
  initial state; the recurrence advances once before each interval, producing
  values from 180 through 599 milliseconds inclusive.

CH4 MUST emit the initial low baseline at zero before applying its first
interval. For seed `1_234`, its first eight timestamps in milliseconds MUST be
`[0, 251, 791, 1380, 1674, 2069, 2477, 2946]`. For the default live seed
`0x5EED`, they MUST be
`[0, 438, 909, 1189, 1370, 1964, 2555, 2815]`. These are normative golden
vectors for every profile; a target-native random-number generator is not a
conforming substitute.

The source MUST provide live timing and an accelerated deterministic test
configuration. Stop MUST cancel or invalidate the active generation so it
cannot emit stale transitions. Restart MUST continue conceptual source time
and levels. Destroying the source MUST prevent later delivery.

The mock MAY use runtime-specific scheduling internally. That mechanism MUST
NOT appear in Domain or Presentation contracts.

### ViewModel behavior

- Host-started adapter observation installs both sinks at most once. Immediate
  capture and acquisition-state callbacks submit facts; starting observation
  MUST NOT claim that the ViewModel is current until those facts are applied
  and a complete semantic revision publishes.
- Host-stopped adapter observation detaches both sinks at most once and does
  not remove the runtime-owned ViewModel state location.
- Applying `captureSnapshot` replaces `state.capture` and its internal capture
  revision atomically.
- Applying `captureMutation` MUST validate `baseRevision`, reproduce the
  publication algorithm exactly, and replace the internal revision. A mismatch
  MUST leave the model unchanged and return the bounded incompatible-fact
  outcome described under Error Handling.
- Applying `acquisitionState` replaces `state.acquisitionState`. Applying
  `.failed(message)` also sets `state.errorMessage` to `message`.
- Applying `operationalFailure` sets acquisition state to failed and exposes
  its bounded diagnostic without applying any rejected ordinary fact.
- `startTapped` clears an old error inside the current GiftUI mutation phase,
  synchronously invokes Start through the application-executor entry contract,
  and maps a thrown failure to bounded error text. Any synchronous repository
  callback caused by Start becomes a later admitted fact and MUST NOT reenter
  the ViewModel.
- `stopTapped` invokes Stop.
- `clearTapped` invokes Clear.
- `visibleDurationChanged` replaces the selected window as an ordinary
  semantic action in the current GiftUI mutation phase.
- Repeated action calls preserve the repository idempotency rules.

Every fact or action that changes observable ViewModel state MUST synchronously
emit at least one model-owned change report before that fact or action returns.
A proven no-op MAY emit none. Reports MUST contain only owner-dirty meaning,
MUST NOT identify properties or values, and MUST coalesce to one dirty bit and
at most one pending wake requirement. Reports MUST NOT trigger reentrant
evaluation.

### Visible range

Presentation MUST compute the visible range as:

```text
window = selectedWindow.duration
end = max(window, capture.duration)
start = max(0, end - window)
visibleRange = start ..< end
```

The range MUST always span exactly the selected duration. An empty two-second
capture displays `0..<2 s`; a 17.3-second capture with a two-second selection
displays `15.3..<17.3 s`.

### Portable hierarchy

The hierarchy MUST be structurally equivalent to:

```text
SignalAnalyzerView
├── header
│   ├── title, subtitle, and a bounded acquisition error line
│   └── square R/S recording toggle
└── WaveformView
│   ├── minus button, time ruler, plus button
│   ├── ChannelWaveformView for CH1
│   ├── ChannelWaveformView for CH2
│   ├── ChannelWaveformView for CH3
│   └── ChannelWaveformView for CH4
```

The waveform area MUST lower as exactly five Canvas occurrences: one grid
Canvas and one trace Canvas for each of the four explicit channels. This is the
application-side workload consumed by SPEC-012 and SPEC-015; it does not let
the application select producer storage or backend realization.

The four channel rows and three visible controls MUST be declared explicitly.
The portable hierarchy MUST NOT require dynamic collections, scrolling,
navigation, menus, animations, gestures, environment values, geometry readers,
gradients, shadows, clipping, opacity, or alpha compositing.

### Status and disabled state

| Acquisition state | Toggle letter | Toggle action |
| --- | --- | --- |
| idle | S | Start |
| running | R | Stop |
| stopped | S | Start |
| failed | S | Start |

The recording letter is the only normal acquisition status indicator. Ready,
Running, Stopped, and Failed labels MUST NOT be drawn. Acquisition errors MUST
appear in the header line beneath the subtitle, constrained to one canonical
text-line height so they cannot overlap the ruler. The full bounded diagnostic
MUST remain in the semantic payload; viewport wrapping and clipping apply.

The toggle remains enabled in every state. Minus is disabled only at `1 s`;
Plus is disabled only at `5 s`. Disabled controls MUST not admit activation.
Clear remains available through the application handler and retains its
specified reset behavior, without a visible control.

### Waveform and ruler

The time ruler MUST display labels for the visible lower bound, midpoint, and
upper bound in seconds rounded to the nearest tenth, omitting the fractional
part for whole seconds. This is display rounding only; capture timestamps and
visible range remain unchanged.

For each channel:

1. Begin with `capture.baselineLevel(for:)` at the retained lower bound.
2. Apply all channel transitions through the visible lower bound to derive the
   starting visible level.
3. Begin the path at the left edge at that level.
4. For each channel transition where
   `visibleLowerBound < timestamp <= visibleUpperBound`, draw a horizontal
   segment to its x coordinate, a vertical segment to the resulting level, and
   continue from there.
5. Draw the final horizontal segment to the right edge.

Horizontal mapping MUST be:

```text
x = (timestamp - visibleLowerBound) / visibleSpan * canvasWidth
```

Low and high MUST map to visibly distinct horizontal levels with nonzero top
and bottom insets. The grid MUST include 11 evenly spaced vertical lines and
one horizontal center line. Its bounds MUST span only the four trace rows,
below the time ruler and between the channel and state labels; no grid line
may pass behind ruler text. Exact colors, insets, stroke widths, caps, joins,
and row sizes are non-normative provided traces and grid remain legible.

The visible HIGH or LOW label MUST reflect the channel level at
`capture.duration`, not merely the last transition retained in the selected
visible window.

### Refresh behavior

The analyzer display refresh interval is 250 milliseconds. Acquisition and
fact admission MAY occur up to 80 times per second. GiftUI MAY apply and
coalesce up to 20 worst-case capture-fact change reports before one frame. A
rendered frame MUST use one internally consistent published model revision and
MUST include every fact and action applied before derivation for that revision
begins. An accepted fact not included in the sealed batch waits for a later
cycle and MUST NOT be reported as already visible.

## State / Lifecycle

The repository acquisition state machine is:

| Current state | Operation | Result | Published state |
| --- | --- | --- | --- |
| idle | start succeeds | Source active | running |
| idle | start fails | Source inactive | failed(message) |
| idle | stop | No change | None |
| running | start | No change | None |
| running | stop | Source inactive | stopped |
| running | clear | Source remains active; capture epoch resets | None |
| stopped | start succeeds | Source active, session resumes | running |
| stopped | start fails | Source inactive | failed(message) |
| stopped | stop | No change | None |
| failed | start succeeds | Source active | running |
| failed | start fails | Source inactive | failed(newMessage) |
| failed | stop | No change | None |
| any | clear | Capture epoch resets | Acquisition state unchanged |

Initial repository state is idle with an empty capture and low baselines.
Starting observation does not change acquisition state. Stopping observation
does not stop acquisition. Teardown MUST stop the source or otherwise prove
that no later callback can reach destroyed repository or Presentation state.

Source generations MUST be unique. A stopped, cancelled, replaced, or
destroyed generation MUST fail closed and produce no later transition.

The observable ViewModel location lifecycle is:

| Event | Required result |
| --- | --- |
| First successful root materialization | Install the provided model and one active registration |
| Repeated transient initializer at the same live identity | Preserve the installed model and registration; ignore the initializer for replacement |
| Admitted replacement succeeds | Stage and validate the candidate, atomically activate it, retire the old registration, and dirty the location |
| Replacement validation, capacity, or attachment fails | Remove partial candidate state and preserve the old model and registration without dirtying solely for the failed attempt |
| Candidate hierarchy omits the location but derivation fails | Preserve the previously published live location |
| A complete published hierarchy omits the location | Retire the registration and release or reset the location |
| Reinsertion after published removal | Materialize fresh state with a new nonaliasing generation |

One model MUST NOT own two locations or two registrations. Descendant reads
MAY borrow the installed model without registering. A successful replacement
remains installed and dirty if later derivation fails; retry MUST rederive
without replaying the replacement.

Application observation and GiftUI observable registration are independent
lifecycles. Stopping repository observation does not detach the live model's
GiftUI registration. Published structural removal detaches the GiftUI
registration but does not call repository observation use cases. Teardown MUST
explicitly stop repository observation, retire the root state location through
publication or runtime shutdown, and prove that stale callbacks and stale
model reports cannot affect a later object graph.

## Capability Requirements

The portable analyzer assumes every MVP configuration supplies all GiftUI
features listed in the MVP scope. It MUST NOT branch on platform identity,
renderer identity, or availability of an individual required UI feature.

If any required UI behavior is absent, initialization or target validation
MUST fail explicitly and that configuration MUST NOT claim Signal Analyzer
conformance. The application MUST NOT substitute a reduced screen.

Monotonic time and scheduling are target/backend capabilities. Their concrete
types and negotiation are outside this Specification. The host MUST provide
them to the concrete source without exposing them to Domain or Presentation.

## Backend Requirements

GiftUI backends used by the analyzer MUST realize the required layout, opaque
color, text, backgrounds, input, disabled state, state invalidation, and line
drawing behavior without analyzer-domain knowledge.

Each target host MUST:

- connect the appropriate dynamic or static GiftUI runtime;
- configure exactly the observable-state and fact capacities specified above;
- compose the repository sinks with the Presentation admission adapter rather
  than the ViewModel;
- schedule a GiftUI cycle after the first pending fact while coalescing later
  wake requests;
- provide a display size on which all four rows and controls are usable;
- translate input into the required button actions;
- compute analyzer frames no more frequently than once per 250 milliseconds;
  a platform MAY scan out the most recent completed frame more frequently
  without rebuilding the analyzer view;
- provide a deterministic mock source for behavioral conformance;
- confine platform, display, input, executor, timing, and hardware code outside
  the portable hierarchy.

Each host MUST validate the exact approved SPEC-015 preset rather than an
application-local approximation. In particular, the portable workload must
produce six action cases, capacities `1/32/1` for snapshot/compact/reserved
fact storage, the exact `20 + 2 + 6 == 28` conforming compact-fact burst, five
Canvas occurrences, five submitted strokes, at least 202 simultaneously live
Path points, 12 live subpaths, 832 snapshotted points, and 16 snapshotted
subpaths. Raspberry Pi fixtures use the approved 240 x 240 extent and 240 x 16
RGB565 region. The nRF52840 fixture uses a 320 x 240 landscape logical extent
for the `KMRTM24024-SPI` module, a 320 x 4 RGB565 region, 640-byte rows, and
2,560-byte raster, payload, and in-flight bounds without a full framebuffer.
The portable hierarchy MUST lay out against the supplied extent rather than
assume a fixed nRF width. The checked-in hierarchy descriptor,
generated workload manifest, `RuntimeProfileLimits`, and assembly report MUST
agree exactly for each preset.

The Raspberry Pi/Linux claim requires execution with framebuffer rendering and
PiScreen display/input evidence. The nRF52840 claim requires static execution
with the `KMRTM24024-SPI` TFT display and its connected input. A host simulator
does not substitute for those connected-hardware claims.

The approved SPEC-015 workload reserves 224 text-scalar and positioned-glyph
slots in each host's layout/render limits. This covers the shared hierarchy's
214-scalar/glyph maximum when a permitted 96-byte ASCII diagnostic is visible,
with ten slots of headroom. Hosts MUST preserve that diagnostic exactly; a
capacity refusal or truncated error text is not a conforming presentation.
The shared preset also reserves 128 text lines for valid diagnostics, including
the 117-line result of a 96-byte LF sequence.

Real GPIO or peripheral acquisition MAY replace the mock behind
`SignalDataSource`, but hardware acquisition is not required for analyzer
application conformance unless a separate target validation explicitly
requires it.

## Error Handling

- Source startup failures MUST produce `.failed(nonemptyMessage)`, remain
  inactive, and reach ViewModel error text.
- A later successful Start MUST clear prior Presentation error text and publish
  running state.
- Invalid channel identifiers and negative timestamps MUST stop acquisition,
  reject the event, and publish failed state with a diagnostic.
- Events older than the retained lower bound MUST be dropped and diagnosed but
  MUST NOT corrupt the current capture or crash the application.
- Capacity overflow MUST use deterministic oldest-first eviction and MUST NOT
  become a fatal error at or below the accepted 80-event-per-second workload.
- Missing required GiftUI or backend behavior MUST fail target validation
  explicitly; it MUST NOT silently degrade the portable screen.
- Stale events from a stopped or replaced source generation MUST be ignored.
- Capture-revision exhaustion MUST follow the terminal repository procedure in
  Capture Publication Values, preserve the last capture without wrap or
  mutation, and prevent reuse of the exhausted analyzer graph.
- Snapshot-slot, compact-ring, runtime-availability, and sequence exhaustion
  MUST reject admission synchronously with the corresponding
  `SignalSinkDeliveryRejection`. Rejection MUST NOT mutate the ViewModel,
  overwrite an accepted fact, or fall back to direct mutation.
- The adapter MUST reserve and attempt one `operationalFailure` fact containing
  the normalized `GiftUIFailureFact` after an ordinary admission rejection or
  repository operational condition. If the reserved slot is unavailable, the host MUST quiesce
  acquisition and preserve the last complete published semantic revision. At
  the accepted workload, any admission rejection is a conformance failure.
- State-location, registration, or replacement-staging exhaustion MUST reject
  the candidate association, remove partial candidate state, and preserve an
  existing live association. Initial materialization failure prevents the
  analyzer root from publishing and requires target policy to quiesce that
  analyzer instance.
- Duplicate ownership or incompatible type/layout association MUST reject the
  new association without reinterpreting storage or adding a second
  registration.
- A stale registration report MUST be rejected and MUST NOT dirty either a
  retired location or a later occupant of the same slot.
- A capture-revision mismatch MUST leave ViewModel capture state unchanged,
  mark the analyzer Presentation scope operationally failed, and require a new
  snapshot through explicit observation restart; it MUST NOT guess or apply a
  partial delta.
- A report during freeze or another prohibited phase MUST mark the affected
  semantic scope dirty and return `mutationPhaseViolationContained` only when
  stable state is proven; otherwise it returns
  `mutationPhaseViolationSafetyNotProven` and target policy MUST quiesce the
  analyzer rather than publish potentially torn state. Reentrancy and
  invariant report outcomes use the corresponding SPEC-010 failure rows and
  never become ordinary mutation success.
- Derivation failure after applied mutations MUST discard partial derived
  output, retain current state as dirty, request a later host-paced cycle, and
  MUST NOT replay or roll back facts, actions, or model replacement.

### Failure normalization and disposition

The owner adapter MUST normalize every analyzer condition that can reach a
coordinator or composition policy with the following total mapping. The
`Outcome` column supplies the exact SPEC-003 category and condition identity;
each failure row is enclosed as `GiftUIOutcome<Void>.failure`. The two phase
rows are selected by the detecting runtime's proof of stable state, not by
policy or diagnostics.

| Producer condition | Outcome | Origin | Affected scope | Containment |
| --- | --- | --- | --- | --- |
| `captureRevisionExhausted` | failure / `invalidProvenance` | `semantic` | `component` | `safetyNotProven` |
| `snapshotCapacityExhausted` | failure / `capacityExhausted` | `presentationIntegration` | `component` | `contained` |
| `factCapacityExhausted` | failure / `capacityExhausted` | `presentationIntegration` | `component` | `contained` |
| `runtimeUnavailable` | failure / `requiredFacilityUnavailable` | `execution` | `runtime` | `safetyNotProven` |
| `sequenceExhausted` | failure / `invalidProvenance` | `presentationIntegration` | `runtime` | `safetyNotProven` |
| `stateLocationCapacityExhausted` | failure / `capacityExhausted` | `observableState` | `component` | `contained` |
| `registrationCapacityExhausted` | failure / `capacityExhausted` | `observableState` | `component` | `contained` |
| `replacementStagingExhausted` | failure / `capacityExhausted` | `observableState` | `operation` | `contained` |
| `duplicateModelOwner` | failure / `invalidIdentity` | `observableState` | `component` | `contained` |
| `incompatibleStateAssociation` | failure / `invalidIdentity` | `observableState` | `component` | `contained` |
| `staleRegistrationReport` | failure / `invalidIdentity` | `observableState` | `operation` | `contained` |
| `identityGenerationExhausted` | failure / `invalidIdentity` | `observableState` | `runtime` | `safetyNotProven` |
| `captureRevisionMismatch` | failure / `invalidProvenance` | `presentationIntegration` | `component` | `contained` |
| `reservedFailureCapacityExhausted` | failure / `capacityExhausted` | `presentationIntegration` | `runtime` | `safetyNotProven` |
| `mutationPhaseViolation`, stable state proven | failure / `invalidPhase` | `observableState` | `activeCycle` | `contained` |
| `mutationPhaseViolation`, stable state not proven | failure / `invalidPhase` | `observableState` | `activeCycle` | `safetyNotProven` |
| `observableStateReentrancyViolation` | failure / `reentrancyViolation` | `observableState` | `activeCycle` | `safetyNotProven` |
| `observableStateInvariantViolation` | failure / `invariantViolation` | `observableState` | `runtime` | `safetyNotProven` |

Unknown analyzer rejection or runtime-condition values MUST normalize to
`unknownProducerCondition`, preserve the known producer origin, use the
smallest scope the adapter can prove, and use `safetyNotProven`. Wrapping,
correlation, semantic diagnostics, and optional diagnostic projection MUST
preserve the normalized condition, origin, scope, and containment.

Disposition MUST then proceed in the SPEC-003 order below. A dash in
`Allowed residual dispositions` means mandatory detecting/coordinator work
leaves no product choice, so no `GiftUIResidualPolicyInput` is constructed and
policy is not invoked.

| Normalized condition and owning operation | Residual context | Mandatory mechanical and coordinator effects | Allowed residual dispositions | Signal Analyzer target selection |
| --- | --- | --- | --- | --- |
| Capture revision exhausted during transition processing or Clear | — | Reject without mutation or wrap, stop source delivery, retain failed repository state, attempt the reserved normalized failure fact, detach all observation, quiesce the analyzer component, and require a fresh complete analyzer graph | — | — |
| Admission capacity failure during observation start | `observationStart` | Reject without overwrite, attempt the reserved normalized failure fact, and detach both sinks | `quiesceAffectedScope` | `quiesceAffectedScope` |
| Admission capacity failure during active delivery | `activeDelivery` | Reject without overwrite, attempt the reserved normalized failure fact, and stop further acquisition delivery after the active callback | `quiesceAffectedScope` | `quiesceAffectedScope` |
| Runtime unavailable, sequence exhausted, or reserved failure slot unavailable | `observationStart` or `activeDelivery`, matching the rejected operation | Reject without wrap or alias, preserve the last complete revision, prevent another normal cycle, and require a fresh runtime/object graph | `quiesceAffectedScope`, `invokeFatalHook` | `quiesceAffectedScope` |
| Identity generation exhausted | `initialModelAttachment` or `modelReplacement`, matching the rejected operation | Reject without alias, preserve any existing live model and the last complete revision, prevent another normal cycle, and require a fresh runtime/object graph | `quiesceAffectedScope`, `invokeFatalHook` | `quiesceAffectedScope` |
| Initial state-location or registration capacity failure | `initialModelAttachment` | Remove partial candidate state and publish no analyzer root | `quiesceAffectedScope`, `invokeFatalHook` | `quiesceAffectedScope` |
| Replacement staging, duplicate owner, incompatible association, or state/registration capacity failure with an existing live model | `modelReplacement` | Remove partial candidate state and preserve the existing model and registration | `continueOperation`, `quiesceAffectedScope` | `continueOperation` |
| Stale registration report | `modelChangeReport` | Reject the report and preserve current dirty state without dirtying a retired or later slot occupant | `continueOperation` | `continueOperation` |
| Capture revision mismatch | `captureFactApplication` | Preserve current capture, mark the analyzer Presentation component failed, detach observation, and require explicit restart with a snapshot | `quiesceAffectedScope` | `quiesceAffectedScope` |
| Contained mutation phase violation | — | Preserve the last complete publication, retain dirty state, and schedule exactly one coordinator-owned retry no earlier than the next 250-millisecond host pace | — | — |
| Mutation phase violation with safety not proven | `modelChangeReport` | Discard partial publication and prevent another normal cycle | `quiesceAffectedScope`, `invokeFatalHook` | `quiesceAffectedScope` |
| Observable-state reentrancy or invariant violation | `modelChangeReport` | Discard partial publication, quiesce runtime health, and prevent another normal cycle | `quiesceAffectedScope`, `invokeFatalHook` | `quiesceAffectedScope` |

Every row with residual choices MUST construct
`GiftUIResidualPolicyInput<SignalAnalyzerResidualPolicyContext>` through its
only public initializer after the mandatory effects complete. Because this
target table has no residual retry choice, `attemptOrdinal` MUST be `0` and
`attemptLimit` MUST be `1`. The contained phase retry is coordinator-owned,
is attempted at most once, and does not enter policy. If it again encounters a
phase violation, the detecting runtime MUST report the safety-not-proven row.
The concrete policy MUST return a member of `allowed` and MUST produce the
target selection shown above for every enumerated input.

Unexpected policy-input construction failure or a policy result outside
`allowed` MUST use SPEC-003's exact host-composition invariant mapping: create
`.invariantViolation` from `.hostComposition` for `.runtime` with
`.safetyNotProven`, invoke no further policy, quiesce runtime health before any
configured fatal hook, and admit no later normal run cycle.

Policy MUST NOT consume `SignalSinkDeliveryRejection`,
`SignalAnalyzerRepositoryCondition`, or `SignalAnalyzerRuntimeCondition`,
narrow affected scope, reinterpret rejection as success, retry without a
bound, or bypass the reserved fact and normal admission boundary.
Quiescence after admission failure MUST prevent later source callbacks without
publishing an ordinary `.stopped` fact that could overwrite the operational
failure. After the reserved failure fact publishes, the host MAY destroy and
recreate the complete analyzer object graph through normal explicit teardown.

Optional SPEC-003 diagnostic projection MAY use platform-appropriate reporting
only after normalized propagation or authoritative state commit. Projection
configuration and sink results MUST NOT affect normalization, mandatory
effects, residual input, policy selection, `SignalAnalyzerDiagnostic`, or
user-visible state. User-visible error text MUST NOT expose unstable
implementation type names or memory addresses and MUST satisfy the 96-byte
bound.

## Performance Requirements

- The acquisition graph MUST sustain 80 transition events per second for at
  least 30 continuous seconds without loss, reordering, duplicate delivery, or
  stale-generation events.
- The display MUST render a consistent latest state at a target cadence of four
  frames per second under the same workload.
- Fact admission and GiftUI mutation cycles MUST accept and apply all 80
  capture publications per second without snapshot-slot, compact-ring, or
  reserved-slot rejection under that workload.
- Up to 20 capture-fact model change reports between frames MUST coalesce to
  one dirty transition and at most one pending wake requirement without
  dropping the accepted facts.
- The implementation MUST NOT require one rendered frame per transition.
- Facts and actions applied before semantic derivation begins MUST appear no
  later than the next scheduled analyzer frame, absent a documented platform
  failure. Merely accepted but not yet sealed facts are not considered applied.
- Static capture storage MUST hold at least 404 transition entries plus four
  baselines.
- Static Presentation integration MUST additionally provide one 404-entry
  snapshot slot, 32 compact fact slots, one reserved failure slot, one model
  location, one active registration, and one replacement-staging record.
- Dynamic storage MAY allocate, but retained logical history MUST remain
  bounded to five seconds and equivalent capacity behavior.
- nRF52840 validation MUST record firmware binary size, static/global RAM,
  estimated or measured stack high-water mark where supported, transition
  storage size, and drawing workspace size.
- Raspberry Pi validation MUST record process memory and observed frame cadence
  under the sustained workload.
- The MVP imposes no smaller numeric memory or binary-size budget, but every
  claimed configuration MUST build, fit, launch, remain responsive, and finish
  the sustained workload without allocation failure or watchdog reset.
- Evidence MUST separately report model storage, state-location and
  registration records, stale-generation protection, snapshot storage,
  compact and reserved fact storage, maximum sealed batch, admission/application
  time, change-report time, dirty-to-publication latency, and dirty-to-frame
  latency.

## Compatibility

The governed implementation MUST preserve the observable application behavior
of the macOS investigation except where accepted ADRs replace desktop-specific
mechanisms or add bounded-baseline behavior.

ADR-027 intentionally changes one timing guarantee from the investigation:
repository sink return no longer means that ViewModel state changed. It means
that a bounded fact was accepted or explicitly rejected. Observable state
changes only when GiftUI later applies an accepted fact. Code in which the
ViewModel implements repository sinks or relies on immediate sink-to-model
mutation is incompatible and MUST migrate to the admission adapter.

The portable Presentation migrates from SwiftUI to GiftUI. Exact SwiftUI source
compatibility, exact pixel output, and identical host code are not required.
The title, recording indicator, controls, channel ordering, visible-range
formula, waveform semantics, and acquisition behavior are compatibility requirements.

Dynamic and static profiles MAY use different physical storage, executor,
observable-registration, dependency-wiring, clock, scheduling, and rendering
implementations. They MUST expose the same portable `@State` source shape,
configured capacities, outcomes, ordering, model identity behavior, Domain
values, and user-visible behavior.

No ABI stability, persistence format, capture export format, or migration of
saved data is promised by this Specification.

## Testing Requirements

### Domain and use-case tests

Tests MUST verify:

- standard channel identifiers, names, order, and initial levels;
- action use cases delegate exactly once;
- observation use cases attach and detach the correct sink;
- capture publication revisions and `.snapshot`, `insertAndTrim`, and `reset`
  values reproduce the repository's complete current capture;
- visible `Duration` values and transition invariants;
- exact, truncated, and invalid diagnostic construction, byte borrowing, and
  byte-identical `BoundedText` projection at every UTF-8 boundary;
- Domain imports no prohibited module.

### Repository tests

Tests MUST verify:

- registration immediately delivers current capture and state;
- replacement and detachment of each single sink;
- synchronous, non-reentrant callback ordering and propagation of each bounded
  sink outcome;
- stable ordering for equal and out-of-order timestamps;
- capture duration and retained lower-bound calculation;
- five-second inclusive time trimming;
- 404-entry minimum capacity and oldest-first overflow;
- per-channel baseline correctness after trimming and overflow;
- invalid-channel and negative-timestamp failure behavior;
- out-of-horizon event dropping and diagnosis;
- start, repeated start, stop, repeated stop, and restart;
- startup failure publication and propagation;
- clear while idle, running, stopped, and failed;
- clear rebases future timestamps and preserves current levels;
- stopped or replaced source generations cannot publish stale events.
- capture revision succeeds at `UInt32.max - 1`, rejects before mutation at
  `UInt32.max`, stops source delivery, records failed state, emits exactly one
  `captureRevisionExhausted` terminal capture publication, and rejects later Start,
  Clear, and source delivery until graph reconstruction.

### Mock-source tests

Tests MUST verify:

- four initial low baselines at time zero;
- each channel's documented deterministic timing pattern;
- exact CH4 golden vectors for seeds `1_234` and `0x5EED`, including wrapping
  arithmetic and advancement before each interval;
- repeatability for a fixed seed and time scale;
- monotonically nondecreasing timestamps;
- idempotent repeated start;
- stop prevents later delivery;
- restart preserves conceptual elapsed time and channel levels;
- teardown prevents later delivery;
- accelerated tests do not change conceptual timestamps.

### Presentation tests

Tests MUST verify:

- initial view state;
- the ViewModel implements neither repository sink;
- host-owned adapter observation start and stop are idempotent and immediate
  current values become admitted facts rather than direct mutation;
- snapshot, capture-mutation, acquisition-state, and operational-failure facts
  apply only inside the GiftUI mutation phase;
- capture mutation validates its base revision and exactly reproduces the
  repository publication;
- capture-revision mismatch preserves current ViewModel capture;
- each intent reaches its use case;
- every finite action case reaches exactly its specified ViewModel intent
  through `SignalAnalyzerActionHandler`, with no default or closure path;
- replacement after pointer down and after admission invokes neither former
  nor replacement ViewModel, while failed replacement preserves the old target;
- a Button-triggered synchronous repository callback is admitted for a later
  cycle and cannot reenter the active ViewModel mutation;
- thrown and published failures appear as error text;
- visible-window selection and exact range calculation;
- the status and disabled-state table for every acquisition state;
- the four explicit channel rows and three explicit controls;
- lower-bound baseline reconstruction and transition-to-path mapping;
- time-ruler lower, midpoint, and upper labels;
- grid line count and trace continuity to both canvas edges.

### Observable-state and admission tests

The same semantic fixtures MUST run against dynamic and static profiles and
verify:

- one root state location preserves one model identity across transient view
  reconstruction and ignores repeated initializers while live;
- successful atomic replacement changes the model and registration once;
- validation, state-location, registration, and staging failures preserve the
  old model and remove partial candidate state;
- failed derivation after replacement keeps the replacement dirty without
  replay or rollback;
- published removal detaches the registration, failed derivation preserves the
  old live set, and reinsertion creates fresh state;
- duplicate ownership and incompatible association fail deterministically;
- stale reports after detach and slot reuse cannot dirty a later occupant;
- report generation is synchronous, no-op omission is safe, 20 reports
  coalesce to one dirty transition and wake, and reports never trigger
  reentrant evaluation;
- snapshot capacity one, compact capacity 32, and reserved capacity one reject
  the next value with the exact bounded outcome and never fall back to direct
  mutation;
- sequence and registration generations never wrap or alias;
- facts from separate physical storage seal and apply in one sequence order,
  each accepted fact applies at most once, and post-seal facts wait;
- same-thread and distinct-executor hosts produce equivalent facts, outcomes,
  semantic revisions, and user-visible state; and
- freeze-phase reports, derivation failure, and publication clearing follow
  the specified dirty-state and containment behavior;
- every `SignalSinkDeliveryRejection`, `SignalAnalyzerRepositoryCondition`,
  and `SignalAnalyzerRuntimeCondition` maps to the exact SPEC-003 outcome,
  condition identity, origin, affected scope, and containment row, while an
  unknown value maps conservatively without invoking policy;
- mandatory detecting and coordinator effects complete before any residual
  policy call, and conditions with no residual choice never invoke policy;
- every residual row constructs a valid
  `GiftUIResidualPolicyInput<SignalAnalyzerResidualPolicyContext>` with
  ordinal zero, limit one, and the exact allowed set, and the concrete target
  policy returns the specified allowed selection; and
- unexpected policy-input failure and an out-of-set policy result use
  SPEC-003's host-composition invariant mapping and prevent later normal
  cycles.

The diagnostic fixture matrix MUST also run with SPEC-003 projection omitted,
enabled, filtered, saturated, dropped, and failing. Every run MUST produce
value-equal normalized outcomes, mandatory effects, residual inputs, policy
results, `SignalAnalyzerDiagnostic` values, semantic revisions, and visible
error state.

### Cross-profile and platform tests

Tests MUST verify:

- one portable hierarchy builds for dynamic and static profiles;
- equivalent deterministic-source state traces on macOS dynamic, macOS static,
  Raspberry Pi/Linux dynamic, and nRF52840 static;
- exact equality between the application hierarchy descriptor, all four
  generated SPEC-015 workload manifests, profile limits, Canvas minima,
  approved Pi/nRF fixture extents, and assembly reports;
- 80 events per second for 30 seconds with four-frame-per-second presentation;
- all corresponding facts are admitted and applied without capacity rejection,
  while change reports and wake intent coalesce;
- required memory and binary evidence;
- framebuffer display and input on Raspberry Pi/PiScreen;
- TFT display and input on nRF52840;
- no platform or hardware dependency enters Domain or portable Presentation.

Rendering snapshots MAY supplement semantic assertions but MUST NOT replace
behavioral, resource, profile, or connected-hardware evidence.

## Acceptance Criteria

- [x] **SA-AC-001:** The feature manifest links the Signal Analyzer and
  observable-reference-state feature chain, accepted ADR-001, ADR-034,
  ADR-004, ADR-011, ADR-014 through ADR-016, ADR-024 through ADR-027,
  historical ADR-002, and this Specification.
- [x] **SA-AC-002:** The analyzer builds with logical Domain, Data,
  Presentation, and target-host responsibilities preserving ADR-001 dependency
  direction.
- [x] **SA-AC-003:** Domain imports no UI framework, GiftUI backend, platform,
  clock, scheduler, GPIO, display, or hardware API.
- [ ] **SA-AC-004:** Presentation imports no concrete Data, platform, clock,
  scheduler, GPIO, renderer, display, or hardware API.
- [ ] **SA-AC-005:** The screen visibly contains the required title, subtitle,
  recording indicator, time ruler, four ordered channel rows, controls, error
  region, grid, and four traces at each approved host extent, including the
  320 x 240 nRF fixture, without target-specific Presentation layout.
- [ ] **SA-AC-006:** The portable hierarchy uses fixed explicit channel and
  window composition and is substantially shared by all four configurations.
- [ ] **SA-AC-007:** Sink registration synchronously delivers revisioned
  current values through the adapter, replacement detaches the old sink, stop
  prevents later callbacks, and every callback returns its bounded outcome.
- [ ] **SA-AC-008:** The complete acquisition graph uses serialized synchronous
  application delivery through the admission adapter, logically distinct
  GiftUI mutation, and no async stream, task, queue, lock, actor, or scheduler
  requirement in portable Domain or Presentation.
- [x] **SA-AC-009:** Start, repeated Start, Stop, repeated Stop, restart, and
  startup failure match the specified state table without duplicate producers.
- [ ] **SA-AC-010:** Clear resets the capture epoch and retained history,
  preserves current channel levels and acquisition state, rebases later
  timestamps, and publishes one cleared capture.
- [ ] **SA-AC-011:** Four 10 Hz channels produce at most 80 accepted transition
  events per second and run for 30 seconds without loss or duplication.
- [ ] **SA-AC-012:** Static storage provides at least 404 transition entries
  and four baselines.
- [x] **SA-AC-013:** Time trimming and capacity overflow evict oldest entries
  while preserving correct levels at the retained lower bound.
- [x] **SA-AC-014:** Equal and out-of-order retained timestamps have stable,
  deterministic ordering; invalid and out-of-horizon events follow specified
  fail/drop behavior.
- [x] **SA-AC-015:** The deterministic mock produces the specified four channel
  patterns and no stale event after stop, restart, or teardown.
- [ ] **SA-AC-016:** Initial Presentation state is idle, empty, two seconds,
  and error-free; applied facts mutate it only in the GiftUI domain and produce
  synchronous model-owned change reports.
- [x] **SA-AC-017:** The recording toggle and adjacent-window controls match all specified
  enabled and disabled states.
- [x] **SA-AC-018:** Visible ranges for 1, 2, and 5 seconds follow the exact
  formula and always span the selected duration.
- [ ] **SA-AC-019:** Every channel waveform starts from the correct baseline,
  applies visible transitions, maps time to x coordinates, and extends to the
  right edge.
- [x] **SA-AC-020:** The ruler shows lower, midpoint, and upper seconds rounded to tenths, omitting the
  fractional part for whole seconds, and the grid contains 11 vertical and one center line.
- [ ] **SA-AC-021:** At 80 events per second, frames use consistent latest
  state at a 250-millisecond target interval without requiring one frame per
  event.
- [ ] **SA-AC-022:** macOS dynamic and static configurations build and execute
  the deterministic conformance scenario.
- [ ] **SA-AC-023:** Raspberry Pi/Linux dynamically executes the analyzer with
  framebuffer output and connected PiScreen display/input evidence.
- [ ] **SA-AC-024:** nRF52840 statically executes the analyzer with connected
  TFT display/input evidence.
- [ ] **SA-AC-025:** nRF52840 evidence records binary, RAM, transition storage,
  drawing workspace, and stack measurements where supported and demonstrates
  that the application fits and runs.
- [ ] **SA-AC-026:** Replacing the mock source with another conforming source
  requires no change to Domain, use cases, admission adapter, ViewModel, or
  portable hierarchy.
- [ ] **SA-AC-027:** Missing required GiftUI behavior fails configuration
  conformance explicitly rather than producing a reduced target-specific UI.
- [ ] **SA-AC-028:** The host, not View construction or the ViewModel, starts
  and stops repository observation and installs the adapter as both sinks.
- [ ] **SA-AC-029:** One capture snapshot slot, 32 compact fact slots, and one
  reserved failure slot admit all required workload facts without rejection;
  the next value at each exact capacity returns the specified rejection.
- [ ] **SA-AC-030:** All accepted facts receive nonzero monotonic `UInt32`
  sequence numbers, seal across physical storage in sequence order, apply at
  most once, and are neither dropped nor replaced by invalidation coalescing.
- [ ] **SA-AC-031:** Capture publications carry exact revisions and bounded
  change descriptions; applying every change reproduces the complete
  repository capture, while a revision mismatch leaves ViewModel capture
  unchanged and fails closed.
- [ ] **SA-AC-032:** The same portable `@State` declaration preserves one
  ViewModel identity and registration across transient reconstruction in
  dynamic and static profiles.
- [ ] **SA-AC-033:** Atomic replacement, failed replacement, failed derivation,
  published removal, and reinsertion match the observable-location lifecycle
  table in both profiles.
- [ ] **SA-AC-034:** State-location, registration, and staging exhaustion,
  duplicate ownership, incompatible association, stale reports, generation
  exhaustion, and phase violations return deterministic bounded outcomes
  without fallback or aliasing.
- [ ] **SA-AC-035:** Twenty applied capture updates coalesce to one owner-dirty
  transition and at most one wake requirement while preserving every accepted
  fact and producing no intermediate semantic publication.
- [ ] **SA-AC-036:** A Button-triggered synchronous repository callback becomes
  a later fact and cannot reenter the active ViewModel mutation; same-thread
  and distinct-executor fixtures produce equivalent results.
- [ ] **SA-AC-037:** The six qualified Button actions compile in every profile
  and the total handler maps each exact case to its required ViewModel intent
  without closure capture, fallback, or retained model.
- [ ] **SA-AC-038:** Model replacement after down or after action admission
  cancels dispatch and invokes neither model; failed replacement preserves the
  former binding and permits only a newly valid interaction.
- [ ] **SA-AC-039:** Embedded evidence shows one address-stable typed model
  location, the configured bounded records and fact storage, no forbidden
  heap/reflection/task/runtime dependencies, and measured assembled RAM,
  flash, stack, admission, mutation, publication, and frame costs.
- [ ] **SA-AC-040:** Exhaustive fixtures normalize every analyzer capacity,
  availability, sequence, identity, revision, and phase condition into the
  exact SPEC-003 outcome fields before composition policy; apply all mandatory
  coordinator effects first; construct only valid
  `GiftUIResidualPolicyInput<SignalAnalyzerResidualPolicyContext>` values for
  remaining choices; and prove optional diagnostic projection cannot change
  `SignalAnalyzerDiagnostic`, semantic state, policy inputs, or dispositions.
- [ ] **SA-AC-041:** Diagnostic fixtures prove exact and truncating
  construction, malformed rejection, byte borrowing, nonempty failure text,
  and byte-identical `BoundedText` projection for the complete 96-byte UTF-8
  boundary matrix in dynamic and static profiles without required allocation.
- [ ] **SA-AC-042:** CH4 produces the specified wrapping LCG sequence and both
  normative timestamp vectors identically in every profile and host fixture.
- [ ] **SA-AC-043:** Capture revision at `UInt32.max` rejects before mutation
  or wrap, stops acquisition, preserves failed current state and the last
  capture, emits the exact normalized reserved failure fact, invokes no
  residual policy, and requires a fresh complete analyzer graph.
- [ ] **SA-AC-044:** `SignalAnalyzerOperationalFailure` can represent only a
  normalized `GiftUIFailureFact` plus bounded semantic diagnostic; success and
  operational outcomes are unrepresentable in source and generated static
  storage.
- [ ] **SA-AC-045:** Every host fixture proves exact equality with SPEC-015's
  workload manifest, runtime limits, `1/32/1` fact stores, 28-fact production
  burst, five-Canvas Drawing minima, Pi extent/region, nRF52840 extent/region
  and 2,560-byte raster/payload/in-flight bounds, and assembly report.

## Implementation Notes

This section is non-authoritative.

### Implementation records

- [SPEC-001 Implementation Plan](../implementation-plans/spec-001-implementation-plan.md)
  is ready and maps all acceptance criteria to ordered implementation and
  evidence tasks. It does not change this Specification's contract.
- [Presentation Admission and Failure Implementation Design](../implementation-designs/spec-001-presentation-admission-and-failure.md)
  describes the replaceable three-store sequencing and owner join selected for
  Milestone 5 without changing this Specification's contract.
- [Four-Host Application Join Implementation Design](../implementation-designs/spec-001-four-host-application-join.md)
  describes the replaceable typed composition-root ownership selected for
  Milestone 6 without changing this Specification's contract.
- [Connected-Target Host Loop Implementation Design](../implementation-designs/spec-001-connected-target-host-loop.md)
  describes the replaceable production-stage and platform-adapter join for
  plan tasks T6.7 and T6.8 without changing this Specification's contract.
- [nRF Static Semantic Records Implementation Design](../implementation-designs/spec-001-nrf-static-semantic-records.md)
  describes the proposed fixed-region representation for T6.8 without changing
  this Specification's contract or claiming the semantic pipeline is complete.
- [nRF Static Layout Records Implementation Design](../implementation-designs/spec-001-nrf-static-layout-records.md)
  explains the replaceable packed workspace/result representation for T6.8;
  host layout evidence does not claim embedded presentation completion.
- [nRF Static Drawing Records Implementation Design](../implementation-designs/spec-001-nrf-static-drawing-records.md)
  explains the replaceable fixed-region path and Drawing-plan realization for
  T6.8 without changing the approved Drawing contract or capacities.
- [SPEC-001 Conformance Report](../conformance/spec-001-conformance.md)
  maps all 45 criteria and preserves the open connected-hardware gates.

### Current implementation evidence

Implementation began with the import of the macOS investigation into
[`demo/SignalAnalyzer`](../../demo/SignalAnalyzer/) at commit `4e1b598`. The
import preserves the investigation's SwiftPM target structure, macOS target,
dependencies, sources, and tests as the baseline for later GiftUI integration.

The imported package built on macOS with eight passing baseline tests. Current
repository and mock-source regression coverage expands that suite to 17 tests,
including startup cleanup, stable ordering, invalid and out-of-horizon event
handling, time and capacity baseline preservation, stale-event rejection,
exact deterministic timing patterns, and teardown lifetime.

The current suite passes with:

```sh
swift test --package-path demo/SignalAnalyzer
```

Checked acceptance criteria above are supported by direct source inspection
and this macOS build/test result. They do not constitute cross-profile,
resource, performance, or connected-hardware conformance evidence. Unchecked
criteria remain required.

The existing SignalAnalyzer playground provides useful starting code and
tests. Migration work can retain its names and object graph while replacing
SwiftUI views with GiftUI and replacing `@MainActor`, Observation,
`ContinuousClock`, and task-based timing where a profile does not provide
them.

The current playground ViewModel directly implements both repository sinks,
starts observation from view construction, and mutates `@Observable` state on
the main actor. Those behaviors conform to superseded ADR-002, not this
revision. They provide historical evidence only and must be replaced by
host-owned observation, the target-composed admission adapter, bounded fact
storage, and GiftUI-phase model mutation before Presentation criteria may be
checked again.

The current dynamic repository retains per-channel lower-bound baselines and
rebases future source timestamps after Clear, and the macOS regression suite
exercises those behaviors. It still publishes unrevisioned complete snapshots
through direct sinks rather than the revisioned snapshot/mutation and bounded
admission contract required by this revision.

A ring buffer plus a four-element baseline array is a natural static storage
strategy. Dynamic profiles may keep array-backed values if measurements remain
viable. The 250-millisecond frame cadence is a useful boundary for coalescing
view invalidations without batching or dropping capture events.

## Open Issues

The nRF display controller, touch controller, connected wiring, and logical
orientation of the `KMRTM24024-SPI` module require hardware confirmation.
The four coordinated fixture amendments were approved on 2026-09-27. The
existing 480 x 320 implementation and its evidence cannot discharge the
320 x 240 landscape connected acceptance gate.

## Deferred and Follow-up Work

[EXP-001](../explorations/exp-001-nrf-hierarchy-derivation.md) preserves the
post-MVP hierarchy derivation/stable-role investigation, evidence plan and
budget questions from the cleanup audit. It changes no current requirement
and does not authorize replacement of the packed nRF implementation.

The Pi investigation preserves partial presentation in
[FW-024](../future-work/fw-024-pi-partial-frame-presentation.md) and cross-frame
reuse in [FW-025](../future-work/fw-025-pi-cross-frame-work-reuse.md). These
items do not alter the complete-frame contract or its acceptance criteria.
[FW-026](../future-work/fw-026-pi-complete-physical-surface-presentation.md)
preserves the excluded physical-surface prototype.
[FW-027](../future-work/fw-027-pi-performance-investigation-resumption.md)
records postponed investigation without waiving the current cadence or
connected-input requirements.


The previously captured [FW-023](../future-work/fw-023-ili9341-240x320-target-variant.md)
is closed as a separate-target idea because the maintainer directed replacement
of the existing nRF target. The replacement remains a current contract-review
blocker, not deferred work. For context, RFC-008
already keeps public binding/projection in
[FW-017](../future-work/fw-017-public-binding-abstraction.md) and fine-grained
property dependency tracking in
[FW-019](../future-work/fw-019-fine-grained-observable-dependency-tracking.md).
Neither is needed for correctness or approval of the fixed Signal Analyzer
contract, and this Specification does not create an additional relationship.

## References

- [Bounded RFC-014 implementation sequence](../iterations/iteration-003-review/rfc-014-implementation-plan.md).

- [ADR-001: Signal Analyzer Application Boundaries](../adrs/adr-001-signal-analyzer-application-boundaries.md)
- [ADR-002: Serialized Synchronous Acquisition Delivery](../adrs/adr-002-serialized-synchronous-acquisition-delivery.md)
- [ADR-034: Five-Second Transition Capture](../adrs/adr-034-five-second-transition-capture.md)
- [ADR-004: Portable Fixed Signal Analyzer Presentation](../adrs/adr-004-portable-fixed-signal-analyzer-presentation.md)
- [ADR-011: Serialized Run Cycle and Semantic Publication](../adrs/adr-011-serialized-run-cycle-and-publication.md)
- [ADR-014: Bounded Cross-Layer Outcome Meaning](../adrs/adr-014-bounded-cross-layer-outcomes.md)
- [ADR-015: Layered Failure Disposition Ownership](../adrs/adr-015-layered-failure-disposition.md)
- [ADR-016: Non-Authoritative Diagnostic Projection](../adrs/adr-016-non-authoritative-diagnostics.md)
- [ADR-024: Structurally Owned Observable Reference State](../adrs/adr-024-structurally-owned-observable-reference-state.md)
- [ADR-025: Coarse Model-Owned Observable Invalidation](../adrs/adr-025-coarse-model-owned-observable-invalidation.md)
- [ADR-026: Profile-Equivalent Bounded Observable State Realization](../adrs/adr-026-profile-equivalent-bounded-observable-state.md)
- [ADR-027: Bounded Presentation-Fact Admission](../adrs/adr-027-bounded-presentation-fact-admission.md)
- [ADR-028: Post-Layout Canvas Derivation and Cycle-Local Plan](../adrs/adr-028-post-layout-canvas-derivation-and-cycle-local-plan.md)
- [ADR-029: Scoped Transient Path Snapshot Semantics](../adrs/adr-029-scoped-transient-path-snapshot-semantics.md)
- [ADR-030: Canonical Normalized Straight-Line Stroke Operation](../adrs/adr-030-canonical-normalized-straight-line-stroke-operation.md)
- [ADR-031: Bounded Canvas Failure and Startup-Gate Integration](../adrs/adr-031-bounded-canvas-failure-and-startup-gate-integration.md)
- [ADR-033: Bounded Application Actions and Model-Target Dispatch](../adrs/adr-033-bounded-application-actions-and-model-target-dispatch.md)
- [SPEC-002: Portable Foundation](spec-002-portable-foundation.md)
- [SPEC-003: Failure Outcomes and Containment](spec-003-failure-outcomes-and-containment.md)
- [SPEC-004: Capability Contribution and Resolution](spec-004-capability-contribution-and-resolution.md)
- [SPEC-005: Deterministic Text Resources](spec-005-text-resources.md)
- [SPEC-006: Declarative View Semantics](spec-006-declarative-view-semantics.md)
- [SPEC-007: Proposal-Based Layout](spec-007-layout.md)
- [SPEC-008: Normalized Rendering](spec-008-rendering.md)
- [SPEC-009: Execution Cycle and Frame Handoff](spec-009-execution-cycle-and-frame-handoff.md)
- [SPEC-010: Observable Reference State](spec-010-observable-reference-state.md)
- [SPEC-011: Button Interaction and Activation Contract](spec-011-interaction.md)
- [SPEC-012: Canvas, Path, and Stroke Drawing](spec-012-canvas-path-stroke-drawing.md)
- [SPEC-013: Dynamic and Static Runtime Profiles](spec-013-runtime-profiles.md)
- [SPEC-014: Raster Backend and Display Integration](spec-014-backend-integration.md)
- [SPEC-015: MVP Target-Host Configuration](spec-015-host-configuration.md)
- [RFC-001: Signal Analyzer Application Architecture](../rfcs/rfc-001-signal-analyzer-application-architecture.md)
- [RFC-008: Observable Reference State Architecture](../rfcs/rfc-008-observable-reference-state-architecture.md)
- [RFC-009: Canvas, Path, and Stroke Drawing Architecture](../rfcs/rfc-009-canvas-path-stroke-drawing-architecture.md)
- [RFC-011: Bounded Application Actions and Model-Target Dispatch](../rfcs/rfc-011-bounded-application-actions.md)
- [PROPOSAL-002: Signal Analyzer Reference Application](../proposals/proposal-002-signal-analyzer-reference-application.md)
- [GiftUI MVP Scope](../iterations/iteration-001-mvp.md)
- [GiftUI Vision](../VISION.md)
- [GiftUI Principles](../PRINCIPLES.md)
- External legacy source: `GIFTUI_SIGNAL_ANALYZER_SPEC.md` in the
  SignalAnalyzer playground repository.
- External legacy source: `GIFTUI_VIEW_FEATURE_PRIORITIES.md` in the
  SignalAnalyzer playground repository.
- External implementation evidence: the SignalAnalyzer playground source and
  tests.
- [SPIKE-003: Portable Observable Reference State Feasibility](../spikes/spike-003-portable-observable-reference-state-feasibility.md)

## Maintainer-requested control revision — 2026-10-01

The maintainer requested replacement of the six visible controls with one
upper-right R/S recording toggle and minus/plus window steppers, square borders,
opaque fills, finger-sized padding, and disabled range endpoints. This amendment
records that explicit requested behavior. It leaves accepted architecture,
finite application operations, capture/Clear semantics, and lifecycle status
unchanged. Borders use existing nested rectangular backgrounds rather than
additional Canvas occurrences. Implementation and validation remain required.

[FW-028](../future-work/fw-028-embedded-owner-partitioned-output-diagnostics.md) preserves the non-blocking partitioned Embedded output diagnostic question from T10.4.

## Deferred and Follow-up Work — iteration closeout

- [FW-027](../future-work/fw-027-pi-performance-investigation-resumption.md): deferred follow-up under the approved closeout exception.
- [FW-032](../future-work/fw-032-nrf-performance-improvement.md): deferred follow-up under the approved closeout exception.
- [FW-033](../future-work/fw-033-connected-validation-follow-up.md): deferred follow-up under the approved closeout exception.

## Approved five-second retention amendment — 2026-10-05

[Explicit approval](../iterations/iteration-002-cleanup/retention-approval.md),
approved RFC-012 and accepted ADR-034 authorize this faithful contract amendment.
All current capture/publication/model/admission count bounds are 404. Time
retention is `max(0, duration - 5s)`, removing only strictly earlier events.
Equal-time arrival order, capacity eviction/baselines, out-of-order rejection,
Clear epoch, snapshot lifetime/replay, reserved failure admission and revision
exhaustion remain unchanged. Four baselines are separate scalar values.
All three nRF stores MUST resize together from 115,392 to 19,392 aggregate bytes;
record width/alignment and unrelated regions/stacks remain unchanged.

The sustained workload remains 30 continuous seconds at 80 delivered events/s:
2,404 accepted capture facts including four initial levels, publication revision
2,404. Delivery count MUST NOT be replaced by retained count. The synchronized
four-channel boundary oracle finishes at 30s with retained cutoff 25s and 404
retained records. Other accepted schedules may have fewer retained events; they
MUST use their actual full-history oracle. Every 1/2/5s view's left-edge level
and path MUST agree with full delivered history. Required tests include
just-before/at/after cutoff, nonzero baselines, equal-time arrival, 404/405,
capacity eviction, snapshot immutability/replay, Clear, disposal and reuse,
and current target presentation/raster equivalence. SA-AC-010/011/012/015/025/043/045
retain their meanings with the new retention bound and unchanged delivery oracle.
Existing timing and physical-coverage exceptions retain their original scope;
no timing or whole-stack success follows from smaller storage.
