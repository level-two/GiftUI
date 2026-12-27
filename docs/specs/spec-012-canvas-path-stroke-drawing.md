---
id: SPEC-012
feature: canvas-drawing
title: Canvas, Path, and Stroke Drawing Contract
status: implementing
authors:
  - codex
created: 2026-08-26
updated: 2026-10-11
proposal:
  - PROPOSAL-006
  - PROPOSAL-007
related_rfcs:
  - RFC-009
  - RFC-014
related_adrs:
  - ADR-037
  - ADR-029
  - ADR-030
  - ADR-031
  - ADR-035
  - ADR-036
related_specs:
  - SPEC-001
  - SPEC-002
  - SPEC-003
  - SPEC-004
  - SPEC-006
  - SPEC-007
  - SPEC-008
  - SPEC-009
  - SPEC-013
  - SPEC-014
  - SPEC-015
related_future_work: []
related_explorations: []
related_spikes:
  - SPIKE-004
  - SPIKE-007
  - SPIKE-008
supersedes: []
superseded_by: []
target_milestone: MVP
---

# SPEC-012: Canvas, Path, and Stroke Drawing Contract

> [I4–I5 Static transition](../reviews/rfc-013/q06/static-runtime.md) ·
> Target and evidence changes await owner review. This contract remains in force.

> **RFC-014 amendment approved — 2026-10-10.** Eugene explicitly approved the
> coordinated amendments presented in `9b2ff666` and requested a precisely scoped
> implementation plan. [Approval record](../iterations/iteration-003-review/rfc-014-spec-approval.md).
> The amendment section controls conflicts with the retained baseline realization.
> Earlier completed evidence applies to `53740a73`, not to this new implementation.

> **Current implementation status — 2026-10-03:** Eugene explicitly authorized this Specification's `implemented` transition after conformance review and the complete 72-check gate. [Human approval](../../Tests/ContractFixtures/SPEC001/Evidence/milestone-10/iteration-closeout-20261003/owner-transition-approval.md) supersedes earlier pending-transition statements; the approved contract is unchanged.

> **Approved contract:** This revision includes the previously approved
> correction for the
> source-composition and Embedded
> error-model failures found by SPIKE-008 and completes the semantic, layout,
> render, execution, capacity, raster, and static-lowering contracts identified
> during completeness review. SPIKE-008 now records corrected macOS and
> hardware-free nRF52840 declaration evidence.
>
> **2026-09-12 implementation-seam amendment:** The previously approved
> revision adds
> the construction-workspace operations required by `CanvasPlanProducer`, the
> additive single-traversal extension contract required to reuse SPEC-008
> lowering, and a compiler-supported `Copyable` static capture associated type
> whose value remains borrowed and uncopied during dispatch. These corrections
> preserve ADR-028 through ADR-031 ownership, lifetime, and resource meaning.
>
> **2026-09-12 completion-seam amendment:** The maintainer explicitly approved
> this focused amendment. It adds an exact completion result to each render
> traversal extension and requires preflight completion after the sole
> traversal and before `sink.begin`, with paired streaming completion before
> `sink.finish`. Implementation may resume through the active plan.

## RFC-014 runtime amendment

Amendment map and review: [RFC-014 specification review](../iterations/iteration-003-review/rfc-014-spec-amendment-review.md).

**Approved contract under ADR-037, with ADR-035/036 access and storage.** This
section replaces the closure-based Canvas declaration, capture lowering and
callable-table representation below. It preserves Path, GraphicsContext stroke
operations, geometry/raster meaning, plan limits, capability/B2 gates and one-shot
handoff. References below to retained closures/capture records mean owned concrete
Canvas values under this amendment; they do not permit an escaping closure fallback.

### Protocol and invocation contract

The authored surface is a View-refining protocol with no authored body/traversal:

```swift
public protocol Canvas: View where Body == Never {
    func draw(in bounds: Rect, context: inout GraphicsContext)
        throws(DrawingError)
}
```

This is an authored-source contract. Required source lowering replaces the draw
witness with the following compiled requirement on the same fixed View domain:

```swift
func _giftUIDraw(in bounds: Rect, context: inout GraphicsContext,
                read: borrowing _GiftUIFrameRead<Domain>) throws(DrawingError)
```

Generated conformance and framework leaf defaults supply Never Body and the
primitive traversal witness; the latter stages once and never evaluates a body
or draws. There is no public `Canvas { ... }` initializer in the amended contract.
An authored concrete Canvas may hold typed model identity and bounded owned
scalars/selection metadata. Its compiled value has no facade, mutable model
reference, service, escaping closure or complete capture buffer. Ordinary custom
views retain SPEC-006's inferred Body; the Canvas default cannot mask them.

`bounds.origin` is `(0, 0)` and bounds.size is the checked resolved nonnegative
Layout size; zero dimensions are valid. The existing framework translation/clip
applies when lowering local geometry. The private invocation bridge constructs
these bounds from the existing CanvasInvocationSource `size` parameter and
receives a freshly validated read for the exact staged owner/model/generation.
Client code never chooses the currently installed model by global/root lookup.

CanvasInvocationSource keeps its existing lookup/invoke/release signatures.
Under the explicitly approved [scoped-source amendment](../iterations/iteration-003-review/rfc-014-spec-approval.md#scoped-canvas-source-constraint-amendment--2026-10-11),
the protocol permits `~Copyable, ~Escapable` conformers, and the producer's
Source constraint and directly necessary forwarding preserve both suppressions.
The lifetime-bearing adapter MUST itself be noncopyable and nonescapable, with
its lifetime tied to actual borrowed owner and staged-value storage. Existing
owned sources remain permitted. These constraints do not change associated
types, invocation signatures, limits, failure order or early-rejection cleanup.
Its host/schema-specialized adapter supplies the FrameRead internally, invokes
exactly one typed witness, maps any access failure and ends the read before
release. No context/pointer/callable-returning lookup is exposed. Static may use
a finite typed switch over concrete Canvas types; Dynamic may use bounded typed
storage. Both stage the same value meaning and enforce identical configured
limits. A type-role table is permitted; pre-expanded occurrence topology is not.

The existing `StaticCanvasLimits` field names remain build-local compatibility
names: maximumStaticCallableCases bounds concrete Canvas witness cases, and
maximumStaticCaptureBytes bounds the largest inline owned Canvas payload. The
case ID is nonzero UInt16, unique per concrete compiled witness type, not per
runtime occurrence or source closure. Repeated occurrences own separate payloads.
`StaticCanvasCallableTable.invoke` additionally receives
`read: borrowing _GiftUIFrameRead<Domain>` with `associatedtype Domain: _GiftUIReadDomain`; the
adapter validates case/payload/schema agreement before invocation. There is no
unlowered-closure fallback. Complete witness coverage is checked before linking
and during structural validation. No target-specific pointer layout enters
portable declarations.

All drawings run after Layout, at most once per occurrence per attempt, in
resolved painter order. Drawing remains synchronous and non-suspending; mutation,
action dispatch, reentry, asynchronous work and escaping context/workspace reads
are forbidden. The existing two-inout `withPath` closure remains supported and
scoped. Body/draw reads require stable live backing and whole-frame mutation
exclusion; no copied frozen model or extra analyzer bank is introduced.

Each staged value is consumed/released immediately after its invocation, or on
abandonment before invocation, exactly once. The caller retains cleanup duty if
producer admission fails before acquisition. No value survives into semantic
publication, pending intent or the backend payload. End all model-data reads at
last use/discard; independent registration/model ownership may remain. Complete
owned geometry survives only through synchronous one-shot offer, then is
released for accepted AND refused offers. Retry uses fresh derivation/current
state, never the old staged value, plan or already-applied mutation.

### Access errors and migration tests

Add `invalidModelAccess` to DrawingError and append
`DrawingProductionError.invalidModelAccess = 9`. A generated witness maps
AccessFailure.invalidPhase to DrawingError.invalidPhase;
wrongOwner/wrongSchema/staleModel to invalidModelAccess; outOfBounds to
invalidValue. Typed DrawingError propagation is otherwise unchanged. The new
production case maps to SPEC-003 `.invalidIdentity`, `.rendering`, `.activeCycle`,
`.contained`. It discards the complete candidate and preserves admitted effects.
Unsafe backing or violated ownership remains invariant/safety-not-proven failure.

Existing detection order remains, with model-key binding immediately before
invoking that occurrence (after identity/order checks). No later occurrence runs
after failure. Early producer rejection, failed key binding, client throw, plan
exhaustion and postcommit failure MUST all discharge acquired staged-value/read
obligations exactly once. One-byte DrawingProductionError and existing compact
result ceilings remain unchanged.

### Amendment acceptance criteria

Baseline DR criteria apply to the protocol witness instead of retained closure
count/size; withPath and raster oracles are unchanged.

- [ ] **DR-RD-001:** Both applications compile authored protocol Canvas without
  body/traversal, preserve ordinary inferred custom Body, and reject missing draw
  witnesses, facade/context escape, wrong domain and forbidden effects on four
  configurations. Static links no retained escaping Canvas closure fallback.
- [ ] **DR-RD-002:** Zero/multiple/repeated concrete Canvas occurrences observe
  exact selected model identity, checked local dimensions and painter order,
  with one invocation per attempt after Layout and no backend client callback.
- [ ] **DR-RD-003:** Every early-acquisition, binding, draw, plan and offer failure
  exercises release counters/owner lifetimes. Accepted/refused offer discards
  geometry; committed replacement remains committed; retries derive fresh state.
- [ ] **DR-RD-004:** Actual concrete payload/witness layouts, plan/scratch, complete
  call-stack and linked allocator evidence fit validated host bounds and Static
  zero heap. Unchanged independent geometry/pixel oracles pass across profiles.

## Summary

This Specification defines the MVP custom-drawing contract: a laid-out
`Canvas`, synchronous scoped graphics context, uniquely owned transient
straight-line `Path`, immutable stroke snapshots, cycle-local plans, canonical
normalized stroke operations, producer capacity validation, and whole-plan
failure before frame offer.

## Scope

The contract is limited to the Signal Analyzer grid and four digital traces:
opaque RGB strokes, integer geometry, `move(to:)`, `addLine(to:)`, positive
line width, butt/round caps, miter/round joins, inherited clipping, painter
order, and dynamic/static profile equivalence.

## Goals

- Invoke each Canvas closure once after layout with its exact resolved size.
- Make live Path aliasing and escape unavailable in the supported source form.
- Snapshot every stroke and lower complete canonical semantics before backend
  consumption.
- Detect all client/producer failures before the one-shot frame offer.
- Validate structural capacity independently of SPEC-004 capability support.

## Non-goals

Fills, curves, closed paths, images, text in Canvas, transforms, client clips,
alpha, gradients, effects, animation, retained/replayable paths or plans,
asynchronous drawing, floating-point geometry, or backend raster algorithms.

## Dependencies

SPEC-002 owns checked geometry; SPEC-003 outcomes; SPEC-004 the existing
`rasterPresentation` capability; SPEC-006 semantic identity; SPEC-007 Canvas
bounds; SPEC-008 operation order/color/clip transport; and SPEC-009 freeze,
publication, one-shot offer, refusal, and dirty rederivation.

## Related ADRs

- ADR-028 requires post-layout, at-most-once synchronous closure invocation
  and cycle-local plan lifetime.
- ADR-029 requires uniquely owned scoped Path mutation and immutable snapshot
  behavior at stroke submission.
- ADR-030 fixes the complete backend-neutral straight-line stroke meaning,
  local-to-surface translation, inherited clipping, order, and synchronous
  borrowed consumption.
- ADR-031 requires complete pre-offer validation and independent structural
  B2 and semantic capability startup gates.

## Terminology

**Canvas invocation** is one synchronous closure call for one resolved Canvas
occurrence in one derivation attempt. **Path snapshot** is immutable ordered
points and explicit subpath ranges captured at one stroke call. **Drawing
attempt** is the pre-publication work for all Canvas occurrences in one
derivation, including refusal recovery that re-expands the current root.
**Drawing plan** is the finite drawing-attempt-local ordered set of every
Canvas snapshot. **Inherited clip** is the SPEC-008 logical clip; Canvas bounds
add no implicit clip. **Canonical raster coverage** is the backend-independent
set of logical pixel centers covered by a stroke before encoding.

## Public Contract

```swift
public struct Canvas: View {
    public typealias Body = Never
    public init(
        _ draw: @escaping (
            inout GraphicsContext,
            Size
        ) throws(DrawingError) -> Void
    )
    public var body: Never { get }
    public func _giftUITraverse<Visitor: _GiftUISemanticTraversalVisitor>(
        _ visitor: inout Visitor
    )
}

public struct GraphicsContext: ~Copyable {
    public mutating func withPath<Result>(
        _ body: (
            inout GraphicsContext,
            inout Path
        ) throws(DrawingError) -> Result
    ) throws(DrawingError) -> Result
    public mutating func stroke(
        _ path: borrowing Path,
        with shading: Shading,
        lineWidth: GeometryScalar
    ) throws(DrawingError)
    public mutating func stroke(
        _ path: borrowing Path,
        with shading: Shading,
        style: StrokeStyle
    ) throws(DrawingError)
}

public struct Path: ~Copyable {
    public mutating func move(to point: Point) throws(DrawingError)
    public mutating func addLine(to point: Point) throws(DrawingError)
}

public struct Shading: Equatable, Sendable {
    public static func color(_ color: Color) -> Shading
}

public struct StrokeStyle: Equatable, Sendable {
    public let lineWidth: GeometryScalar
    public let lineCap: LineCap
    public let lineJoin: LineJoin
    public init(
        lineWidth: GeometryScalar = 1,
        lineCap: LineCap = .butt,
        lineJoin: LineJoin = .miter
    )
}

public enum LineCap: UInt8, Equatable, Sendable {
    case butt = 0
    case round = 1
}

public enum LineJoin: UInt8, Equatable, Sendable {
    case miter = 0
    case round = 1
}

public enum DrawingError: Error, Equatable, Sendable {
    case invalidValue
    case invalidPathState
    case arithmeticOverflow
    case capacityExhausted
    case invalidScope
    case invalidPhase
    case reentrancyViolation
    case invariantViolation
}
```

`GraphicsContext` is supplied only by Canvas. `Path` is supplied only to the
nonescaping `withPath` body and is noncopyable. Neither has a public
initializer. Their borrows MUST NOT escape, cross an asynchronous boundary, or
survive the Canvas invocation. Every closure is synchronous and non-suspending.
It MAY read values frozen for the enclosing derivation but MUST NOT mutate
GiftUI-observed state, dispatch an action, submit an execution fact, request a
wake, start or reenter a cycle, or query capability/backend identity. A
detectable GiftUI phase violation aborts the attempt as `.invalidPhase`; cycle
reentry aborts it as `.reentrancyViolation`. Side effects outside GiftUI's
observation and action contracts are unsupported and receive no replay or
exactly-once guarantee.

`Canvas.Body` is `Never`. Reading `body` is an invariant violation. `Canvas`
conforms to SPEC-006's `_GiftUISemanticPrimitivePayload` marker and its
traversal override calls `visitor.visitPrimitive(self)` exactly once. The
visitor stages one semantic leaf with the exact SPEC-006 structural identity;
it MUST NOT evaluate `body`, create a child, invoke the draw closure, or expose
the closure through a public or package closure-returning lookup. The package
invocation bridge specified below invokes the private representation without
returning, borrowing, or otherwise exposing it. Only the
`CanvasInvocationSource.invokeCanvas` implementation for the staged semantic
result may reference that bridge. Dynamic and static semantic storage MAY
encode the staged callable differently, but both MUST associate the concrete
Canvas payload with that exact identity until the post-layout invocation
defined below.

`withPath` passes its active `GraphicsContext` and one new `Path` as the
body's two exclusive `inout` parameters. Client source MUST perform stroke
submission through that supplied context parameter; it MUST NOT capture or
access the outer context while `withPath` is active. This shape permits stroke
submission followed by further mutation and another submission of the same
scoped Path without overlapping access to the outer context.

Every public throwing declaration uses typed `throws(DrawingError)`. A Canvas
or `withPath` body therefore cannot introduce an arbitrary `any Error` value.
Portable trailing-closure source MUST state `throws(DrawingError)` explicitly
where the supported compiler does not infer the typed thrown value.

The following is the normative supported composition shape:

```swift
Canvas { (context, size) throws(DrawingError) in
    let shading = Shading.color(Color(red: 255, green: 255, blue: 255))
    try context.withPath { (context, path) throws(DrawingError) in
        try path.move(to: Point(x: 0, y: 0))
        try path.addLine(to: Point(x: size.width, y: size.height))
        try context.stroke(path, with: shading, lineWidth: 2)

        try path.addLine(to: Point(x: size.width, y: 0))
        try context.stroke(path, with: shading, lineWidth: 2)
    }
}
```

The public `Canvas` initializer remains one portable closure-based source
surface. A dynamic profile MAY retain that closure in a bounded profile-owned
wrapper until post-layout invocation. Its semantic-result adapter copies the
concrete `Canvas` payload under the occurrence identity and implements
`CanvasInvocationSource.invokeCanvas` by calling `_giftUIInvokeCanvas`; no
other package client may reference that bridge. A static profile MUST instead
lower each statically known Canvas expression during its required
source-generation step while preserving the same concrete `Canvas` payload
and public source surface.
The generator assigns each syntactic expression one nonzero `UInt16` callable
ID, emits one fixed-layout capture record containing exactly the values read by
that closure, and emits one finite `StaticCanvasCallableTable` switch case for
the ID. Repeated runtime occurrences reuse the syntactic ID but own distinct
capture records. The generated capture union's size is the greatest case size,
not the sum of all cases.

Every capture type MUST have statically known size and alignment, require no
heap allocation or reference-counted closure context, and be usable in the
static target image without reflection or existential storage. Capturing an
unsupported value, exceeding `maximumStaticCaptureBytes`, assigning more than
`maximumStaticCallableCases` IDs, or failing to prove complete ID coverage is a
static build error; the generator MUST NOT fall back to retaining the source
closure. The generated static `Canvas` representation replaces the private
closure field with the nonzero callable ID and inline generated capture record,
and the generated implementation of `_giftUIInvokeCanvas` dispatches that
representation through the finite table. At semantic staging the static
profile copies that generated concrete payload under the occurrence identity.
A production static build containing an unlowered closure-based `Canvas`
expression MUST fail before linking; the checked-in declaration-only fallback
MUST NOT enter a production static image. Invocation preserves the exact scoped
`inout GraphicsContext`, `Size`, typed `throws(DrawingError)`, order, and
release semantics. The generated capture record is destroyed immediately
after invocation and no later than cycle finalization.

An address-stable observable-model location MAY be captured only through its
approved static storage handle: the record borrows that handle, performs no
retain/release, and the host proves the location outlives the invocation.
Capturing an ordinary heap-owned class reference, existential, weak/unowned
runtime box, or dynamically sized collection is unsupported in the static
profile and fails generation.

`StrokeStyle` construction with nonpositive width creates an invalid style
marker; the next stroke throws `.invalidValue` before snapshotting. The
line-width overload is exactly the style overload using `.butt` and `.miter`.
`Shading.color` preserves the exact SPEC-008 opaque RGB value.

## Module Contract

`GiftUI` owns the public declarations, typed Canvas primitive payload, and the
non-returning package invocation bridge. `GiftUISemanticCore` stages the
borrowed payload under SPEC-006 identity. The concrete profile-owned semantic
result copies the payload into bounded staged storage and exposes invocation
only by conforming its drawing-attempt adapter to `CanvasInvocationSource`.
`GiftUISemanticCore` does not import `GiftUIDrawing`, add a Canvas-specific
visitor category, or own another identity relation.

`GiftUIDrawing` owns scoped construction, static callable-table contract,
drawing plan, plan validation, post-layout invocation, combined render
preflight/streaming, and recording fixtures. It imports `GiftUI`,
`GiftUISemanticCore`, `GiftUILayout`, `GiftUIRenderLowering`,
`GiftUIRenderCore`, and `GiftUIExecution`; it MUST NOT import a runtime profile,
failure owner, capability implementation, backend, rasterizer, platform,
driver, OS/RTOS, HAL, or hardware target. Its combined producer reuses the
SPEC-008 traversal and validation implementation; it MUST NOT fork ordinary
fill, glyph, style, clip, damage, or text-resource semantics.

`GiftUIRenderCore` owns `StraightLineStrokeHeader`, `StraightLineStrokeView`,
and `DrawingOperationSink` because backends consume those contracts without
importing `GiftUIDrawing`. Runtime profiles supply concrete semantic, callable,
plan, and production workspace. The runtime coordinator imports the focused
owners and invokes drawing at the phase defined below. The owner adapter maps
local errors to SPEC-003; neither drawing module imports a failure owner.

This Specification is the reviewed downstream extension point anticipated by
SPEC-006's generic primitive payload. It adds the `.canvas` meanings below to
SPEC-007's and SPEC-008's closed package vocabularies without changing any
previous case, raw value, traversal order, or non-Canvas result. Approval of
this Specification is required before those additive cases are authoritative.

## Types / APIs

```swift
extension Canvas {
    package func _giftUIInvokeCanvas(
        context: inout GraphicsContext,
        size: Size
    ) throws(DrawingError)
}

package struct DrawingLimits: Equatable, Sendable {
    package let maximumLineWidth: GeometryScalar
    package let maximumCanvasOccurrences: UInt16
    package let maximumLivePathPoints: UInt16
    package let maximumLivePathSubpaths: UInt16
    package let maximumPlanStrokes: UInt16
    package let maximumPlanPoints: UInt16
    package let maximumPlanSubpaths: UInt16
    package let maximumNormalizedStrokeOperations: UInt16
    package init?(maximumLineWidth: GeometryScalar,
                  maximumCanvasOccurrences: UInt16,
                  maximumLivePathPoints: UInt16,
                  maximumLivePathSubpaths: UInt16,
                  maximumPlanStrokes: UInt16,
                  maximumPlanPoints: UInt16,
                  maximumPlanSubpaths: UInt16,
                  maximumNormalizedStrokeOperations: UInt16)
}

package struct StaticCanvasLimits: Equatable, Sendable {
    package let maximumStaticCallableCases: UInt16
    package let maximumStaticCaptureBytes: UInt16
    package init?(maximumStaticCallableCases: UInt16,
                  maximumStaticCaptureBytes: UInt16)
}

package protocol StaticCanvasCallableTable {
    associatedtype CaptureStorage
    var callableCaseCount: UInt16 { get }
    func captureByteCount(for id: UInt16) -> UInt16?
    mutating func invoke(
        id: UInt16,
        captures: borrowing CaptureStorage,
        context: inout GraphicsContext,
        size: Size
    ) throws(DrawingError)
}

package protocol CanvasInvocationSource: ~Copyable, ~Escapable {
    associatedtype Identity: Equatable, Sendable
    var canvasOccurrenceCount: UInt16 { get }
    func canvasIdentity(at index: UInt16) -> Identity?
    mutating func invokeCanvas(
        at identity: Identity,
        context: inout GraphicsContext,
        size: Size
    ) throws(DrawingError)
    mutating func releaseCanvas(at identity: Identity)
}

package struct DrawingPlanSummary: Equatable, Sendable {
    package let canvasOccurrenceCount: UInt16
    package let strokeCount: UInt16
    package let pointCount: UInt16
    package let subpathCount: UInt16
    package let normalizedStrokeOperationCount: UInt16
    package init(canvasOccurrenceCount: UInt16,
                 strokeCount: UInt16,
                 pointCount: UInt16,
                 subpathCount: UInt16,
                 normalizedStrokeOperationCount: UInt16)
}

package struct SubpathRange: Equatable, Sendable {
    package let firstPoint: UInt16
    package let pointCount: UInt16
    package init?(firstPoint: UInt16, pointCount: UInt16)
}

package struct StraightLineStrokeHeader: Equatable, Sendable {
    package let color: Color
    package let lineWidth: GeometryScalar
    package let lineCap: LineCap
    package let lineJoin: LineJoin
    package let surfaceOrigin: Point
    package let inheritedClip: Rect
    package let pointCount: UInt16
    package let subpathCount: UInt16
    package init(color: Color,
                 lineWidth: GeometryScalar,
                 lineCap: LineCap,
                 lineJoin: LineJoin,
                 surfaceOrigin: Point,
                 inheritedClip: Rect,
                 pointCount: UInt16,
                 subpathCount: UInt16)
}

package protocol StraightLineStrokeView {
    var header: StraightLineStrokeHeader { get }
    func point(at index: UInt16) -> Point?
    func subpath(at index: UInt16) -> SubpathRange?
}

package protocol DrawingPlanView {
    associatedtype Identity: Equatable, Sendable
    var summary: DrawingPlanSummary { get }
    func strokeCount(of canvas: Identity) -> UInt16?
    func strokeHeader(of canvas: Identity, at index: UInt16)
        -> StraightLineStrokeHeader?
    func point(of canvas: Identity, stroke: UInt16, at index: UInt16) -> Point?
    func subpath(of canvas: Identity, stroke: UInt16, at index: UInt16)
        -> SubpathRange?
}

package protocol DrawingPlanWorkspace: DrawingPlanView {
    var capacity: DrawingLimits { get }
    var isActive: Bool { get }
    mutating func acquire() -> Bool
    mutating func discard()
    mutating func reset()
}

package protocol DrawingPlanConstructionWorkspace: DrawingPlanWorkspace {
    mutating func withCanvasContext<Result>(
        identity: Identity,
        surfaceOrigin: Point,
        inheritedClip: Rect,
        _ body: (
            inout GraphicsContext
        ) throws(DrawingError) -> Result
    ) throws(DrawingError) -> Result
    mutating func seal(
        canvasOccurrenceCount: UInt16
    ) -> DrawingPlanResult
}

package struct RenderExtensionVisit: Equatable, Sendable {
    package let operationCount: UInt16
    package init(operationCount: UInt16)
}

package enum RenderExtensionVisitResult: Equatable, Sendable {
    case success(RenderExtensionVisit)
    case failure(RenderProductionError)
}

package enum RenderExtensionCompletionResult: Equatable, Sendable {
    case success
    case failure(RenderProductionError)
}

package protocol RenderPreflightExtension {
    associatedtype Identity: Equatable, Sendable
    mutating func visit(
        scope: SemanticRenderScope,
        identity: Identity,
        bounds: Rect,
        clip: Rect
    ) -> RenderExtensionVisitResult
    mutating func complete() -> RenderExtensionCompletionResult
}

package protocol RenderStreamingExtension {
    associatedtype Identity: Equatable, Sendable
    associatedtype Sink: RenderOperationSink
    mutating func visit(
        scope: SemanticRenderScope,
        identity: Identity,
        bounds: Rect,
        clip: Rect,
        sink: inout Sink
    ) -> RenderExtensionVisitResult
    mutating func complete() -> RenderExtensionCompletionResult
}

extension RenderProducer {
    package static func preflight<
        Semantic, Layout, Metrics, Workspace, Extension
    >(
        semantic: borrowing Semantic,
        layout: borrowing Layout,
        textMetrics: borrowing Metrics,
        surfaceBounds: Rect,
        damageMode: RenderDamageMode,
        limits: RenderLimits,
        configuredSinkCapacity: RenderSinkCapacity,
        workspace: inout Workspace,
        extensionVisitor: inout Extension
    ) -> RenderProductionResult
    where Semantic: SemanticRenderView,
          Layout: ResolvedRenderLayoutView,
          Metrics: CanonicalTextMetricsView,
          Workspace: RenderProductionWorkspace,
          Extension: RenderPreflightExtension,
          Semantic.Identity == Layout.Identity,
          Semantic.Identity == Workspace.Identity,
          Semantic.Identity == Extension.Identity

    package static func produce<
        Semantic, Layout, Metrics, Workspace,
        PreflightExtension, StreamingExtension, Sink
    >(
        semantic: borrowing Semantic,
        layout: borrowing Layout,
        textMetrics: borrowing Metrics,
        surfaceBounds: Rect,
        damageMode: RenderDamageMode,
        rootForeground: Color,
        limits: RenderLimits,
        expectedHeader: RenderPlanHeader,
        workspace: inout Workspace,
        preflightExtension: inout PreflightExtension,
        streamingExtension: inout StreamingExtension,
        sink: inout Sink
    ) -> RenderProductionResult
    where Semantic: SemanticRenderView,
          Layout: ResolvedRenderLayoutView,
          Metrics: CanonicalTextMetricsView,
          Workspace: RenderProductionWorkspace,
          PreflightExtension: RenderPreflightExtension,
          StreamingExtension: RenderStreamingExtension,
          Sink: RenderOperationSink,
          Semantic.Identity == Layout.Identity,
          Semantic.Identity == Workspace.Identity,
          Semantic.Identity == PreflightExtension.Identity,
          Semantic.Identity == StreamingExtension.Identity,
          StreamingExtension.Sink == Sink
}

package protocol DrawingOperationSink: RenderOperationSink {
    mutating func straightLineStroke<Stroke: StraightLineStrokeView>(
        _ stroke: borrowing Stroke
    ) -> Bool
}

package enum DrawingProductionError: UInt8, Equatable, Sendable {
    case invalidValue = 0
    case invalidPathState = 1
    case arithmeticOverflow = 2
    case capacityExhausted = 3
    case invalidScope = 4
    case invalidPhase = 5
    case reentrancyViolation = 6
    case operationCapacityExhausted = 7
    case invariantViolation = 8
}

package enum DrawingPlanResult: Equatable, Sendable {
    case success(DrawingPlanSummary)
    case failure(DrawingProductionError)
}

package enum CanvasPlanProducer {
    package static func derive<Source, Layout, Workspace>(
        source: inout Source,
        layout: borrowing Layout,
        executionContext: ExecutionContext,
        limits: DrawingLimits,
        workspace: inout Workspace
    ) -> DrawingPlanResult
    where Source: CanvasInvocationSource & ~Copyable & ~Escapable,
          Layout: ResolvedRenderLayoutView,
          Workspace: DrawingPlanConstructionWorkspace,
          Source.Identity == Layout.Identity,
          Source.Identity == Workspace.Identity
}

package enum CanvasRenderProducer {
    package static func preflight<Semantic, Layout, Metrics, Plan, Workspace>(
        semantic: borrowing Semantic,
        layout: borrowing Layout,
        textMetrics: borrowing Metrics,
        drawingPlan: borrowing Plan,
        surfaceBounds: Rect,
        damageMode: RenderDamageMode,
        rootForeground: Color,
        limits: RenderLimits,
        configuredSinkCapacity: RenderSinkCapacity,
        workspace: inout Workspace
    ) -> RenderProductionResult
    where Semantic: SemanticRenderView,
          Layout: ResolvedRenderLayoutView,
          Metrics: CanonicalTextMetricsView,
          Plan: DrawingPlanView,
          Workspace: RenderProductionWorkspace,
          Semantic.Identity == Layout.Identity,
          Semantic.Identity == Plan.Identity,
          Semantic.Identity == Workspace.Identity

    package static func produce<
        Semantic, Layout, Metrics, Plan, Workspace, Sink
    >(
        semantic: borrowing Semantic,
        layout: borrowing Layout,
        textMetrics: borrowing Metrics,
        drawingPlan: borrowing Plan,
        surfaceBounds: Rect,
        damageMode: RenderDamageMode,
        rootForeground: Color,
        limits: RenderLimits,
        expectedHeader: RenderPlanHeader,
        workspace: inout Workspace,
        sink: inout Sink
    ) -> RenderProductionResult
    where Semantic: SemanticRenderView,
          Layout: ResolvedRenderLayoutView,
          Metrics: CanonicalTextMetricsView,
          Plan: DrawingPlanView,
          Workspace: RenderProductionWorkspace,
          Sink: DrawingOperationSink,
          Semantic.Identity == Layout.Identity,
          Semantic.Identity == Plan.Identity,
          Semantic.Identity == Workspace.Identity
}
```

`DrawingPlanSummary.init` and `StraightLineStrokeHeader.init` are nonfailing
package construction seams for their cross-module producers. They copy the
supplied values exactly and perform no normalization. The drawing producer or
profile workspace MUST complete all applicable limit, range, geometry, style,
clip, identity, and summary-consistency validation before construction. A
consumer that observes an impossible constructed value reports
`.invariantViolation`; these initializers do not make unvalidated input valid.

`StaticCanvasCallableTable.CaptureStorage` is implicitly `Copyable` because the
pinned compilers cannot suppress `Copyable` on an associated type. This source
shape does not authorize copying during dispatch: generated capture storage
MUST remain fixed-layout and inline, `invoke` receives only a borrow, the table
MUST NOT copy or retain it, and the occurrence owner MUST invalidate its sole
logical record immediately after normal or throwing invocation. Its fields
remain limited to the approved statically sized capture set.

`DrawingPlanConstructionWorkspace.withCanvasContext` is the sole mutation seam
used by `CanvasPlanProducer`. It registers the exact Canvas identity once,
binds one fresh scoped context to that occurrence's live-Path and immutable-plan
storage, and fixes the supplied surface origin and inherited clip for every
stroke submitted by `body`. It invokes `body` exactly once and poisons the
context and live Path on every exit. `seal(canvasOccurrenceCount:)` validates
the complete stored identities and totals, constructs the exact summary, and
makes the immutable view available only on success. Neither operation exposes
concrete storage or profile identity.

The render-extension declarations are additive SPI owned by
`GiftUIRenderLowering` under this downstream Specification. The existing
SPEC-008 `RenderProducer.produce` remains unchanged for non-Canvas callers.
The extended overloads execute the same ordinary preflight and streaming
implementation and call the extension visitor exactly once at each semantic
scope, after that scope's ordinary local operation and before its children.
They pass the exact semantic identity, resolved bounds, and resolved inherited
logical clip before SPEC-008's surface intersection. This preserves the clip
stored during post-layout plan derivation; the producer and backend still
apply the render surface bound independently. Each successful visit reports
only its added operation count;
checked addition, render/workspace capacity, and configured or actual sink
capacity remain owned by the producer. A failure aborts before `begin` during
preflight or causes the one begun stream to discard during streaming.

After every scope visit and all producer-owned traversal validation succeed,
the producer calls that traversal's extension `complete()` exactly once,
including for a successful traversal containing zero Canvas scopes. It does
not call `complete()` after a failed visit or failed producer validation.
Preflight completion occurs after the sole complete preflight traversal and all
combined header and capacity checks, but before `sink.begin`; failure returns
that exact `RenderProductionError` without a sink lifecycle call. Streaming completion
occurs after the sole complete streaming traversal and before `sink.finish`;
failure calls `sink.discard()` exactly once and returns that exact error. A
completion method MUST validate only its call-local accumulated extension
state against the same borrowed immutable source used by its visits. It MUST
NOT recurse through semantic or layout scopes, retain a borrow, emit an
operation, call a sink lifecycle method, or change the producer-owned header,
capacity, snapshot, foreground, damage, or ordinary-operation rules.

Extended `preflight` acquires and resets the workspace, performs no sink call,
and returns the complete ordinary-plus-extension header only after successful
preflight completion. Extended `produce` repeats the same combined preflight
against the actual sink capacity, requires exact equality with
`expectedHeader`, and successfully completes the preflight extension before
`begin`, then streams through one begin/finish transaction. It requires a
successful streaming completion, equal preflight and streaming extension
operation totals, and unchanged semantic/layout snapshots before `finish`.
It MUST NOT retain operations, create a second identity or foreground stack,
or fork any ordinary traversal rule.

The existing SPEC-007 `SemanticLayoutPrimitive` enum gains exactly one case,
`.canvas`. The existing SPEC-008 `SemanticRenderScope` enum gains exactly one
case, `.canvas`. These are additive package-SPI amendments; every pre-existing
case and behavior remains unchanged. Canvas uses SPEC-006's existing generic
primitive visitor operation and therefore adds no visitor category.

All limits MUST be positive. `DrawingLimits` applies to one complete drawing
attempt across all Canvas occurrences. `maximumCanvasOccurrences`, plan
strokes, plan points, plan subpaths, and normalized stroke operations are
global attempt totals. `maximumLivePathPoints` and
`maximumLivePathSubpaths` apply to the one active `withPath`; nested
`withPath` is rejected as `.reentrancyViolation`, so there is exactly one live
Path per attempt. A successful stroke snapshot consumes plan totals but does
not reset live-Path totals; leaving `withPath` resets the live totals only.
`maximumLineWidth` is the greatest client width admitted by the selected
producer/raster configuration; a positive width above it throws
`.capacityExhausted` before snapshotting.

`maximumNormalizedStrokeOperations` MUST be greater than or equal to
`maximumPlanStrokes`; otherwise `DrawingLimits.init` returns `nil`.
`maximumLineWidth <= 0` also makes that initializer return `nil`.
`StaticCanvasLimits` is valid only when both values are nonzero. The generated
table's case count and greatest capture size MUST not exceed those limits.
Counts and indices are exact `UInt16` values; a count equal to its limit
succeeds. `SubpathRange` requires `pointCount > 0` and checked
representability of its exclusive end. Production host values are downstream
configuration; this contract's fixtures inject artificial limits.

`DrawingPlanWorkspace.acquire()` returns `false` without mutation when already
active. After successful acquisition, plan accessors are unavailable until
`derive` succeeds. The summary counts every invoked Canvas including one that
submits no stroke, and `normalizedStrokeOperationCount` MUST equal
`strokeCount`. On success, `strokeCount(of:)` returns zero for an admitted
Canvas with no stroke and `nil` for a non-Canvas identity. Every Canvas
identity and stroke index below its reported count and every point/subpath
index below its header count MUST resolve; an index at or above a reported
count returns `nil`. Missing in-range data, duplicate Canvas identity,
summary/count disagreement, or access after discard/reset is
`.invariantViolation`. Stored points are already translated surface
coordinates; `surfaceOrigin` is retained as coordinate-space metadata and
MUST NOT be reapplied. `discard` invalidates all staged records without
publishing them; `reset` releases storage and returns the workspace to idle.

The SPEC-008 operation count includes each straight-line stroke as exactly one
operation. `DrawingOperationSink` extends, rather than replaces, SPEC-008's
ordered stream protocol. A borrowed stroke view is valid only during the call.
`CanvasRenderProducer` is the sole production entry point for a configuration
that admits Canvas. It performs SPEC-008's complete ordinary traversal and
adds `.canvas` handling in the same traversal; it calls `begin` and `finish`
exactly once for the combined stream. A non-Canvas configuration MAY continue
using SPEC-008's `RenderProducer`, and both entry points MUST produce identical
ordinary-operation transcripts when `drawingPlan.summary` contains zero
Canvas occurrences.

`CanvasRenderProducer.preflight` constructs a Canvas preflight extension over
the borrowed plan and delegates to the extended `RenderProducer.preflight`.
`CanvasRenderProducer.produce` constructs matching Canvas preflight and
streaming extensions and delegates to the extended `RenderProducer.produce`.
Each Canvas extension's `complete()` requires exact equality between its
visited Canvas-occurrence, stroke, point, subpath, and normalized-stroke totals
and `drawingPlan.summary`. `CanvasRenderProducer` MUST NOT inspect a completed
visitor outside the delegate, independently recurse through semantic or layout
scopes, or perform another authoritative preflight traversal.

`preflight` performs the complete immutable combined traversal without a sink.
It acquires and resets the caller-owned render workspace within the call and
retains no borrow. On success it returns `.success` with the exact header that
`produce` must later receive as `expectedHeader`. `produce` repeats the same
traversal inside offer; any difference from that header or from the plan
summary is `.invariantViolation` before `begin`. The plan-summary comparison is
performed by the preflight extension's one completion call after all visits,
so it includes a missing final zero-stroke Canvas and every final point or
subpath count without guessing traversal termination. A preflight capacity
shortfall returns SPEC-008 `.capacityExhausted`; no partial header is exposed.

## Behavior

### Invocation and path construction

Canvas adds `.canvas` to SPEC-007's `SemanticLayoutPrimitive` and `.canvas` to
SPEC-008's `SemanticRenderScope`. It is a semantic and layout leaf with zero
children. On each axis its ideal dimension is the present proposal or zero
when that axis is absent; the ordinary SPEC-007 cap and frame-modifier rules
then determine its resolved bounds. Canvas adds no clip, hit region, child,
text scalar, glyph, or ordinary paint operation. Its render scope maps to its
own exact layout identity.

After state freeze and complete layout, while SPEC-009 remains in `.deriving`
and before semantic publication, `CanvasPlanProducer.derive` visits Canvas
occurrences in resolved painter order. It verifies that
`executionContext.phase == .deriving`, that the context names the active cycle
with `cycle != nil`, that `semanticRevision` names the latest complete
publication or is `nil` before the first publication, and that
`candidateFrame == nil`. It then verifies that
`source.canvasOccurrenceCount` equals both the semantic Canvas count and the
number of matching resolved layout identities. Each in-range identity must
resolve exactly once. In a dynamic profile the semantic-result adapter owns a
bounded copy of the concrete `Canvas` payload from expansion through this
step. In a static profile it owns the generated concrete payload containing
the callable ID and inline capture record. In both profiles
`CanvasPlanProducer` invokes only `CanvasInvocationSource.invokeCanvas`; that
adapter calls the payload's non-returning `_giftUIInvokeCanvas` bridge, which
dispatches the private dynamic closure or generated static callable table.
The producer invokes each occurrence at most once with a fresh scoped context
and the exact `Size` from that Canvas's resolved bounds. A callable is not
invoked during semantic expansion, measurement, `.publishing`, backend offer,
capability resolution, or recursive retry.

For each occurrence the producer enters
`workspace.withCanvasContext(identity:surfaceOrigin:inheritedClip:_:)` with
the exact identity, resolved bounds origin, and inherited logical clip, then
invokes the source only inside that body. After all occurrences and releases
succeed, it calls `workspace.seal(canvasOccurrenceCount:)` exactly once with
the validated source count and returns that exact result. It does not access a
profile-private live Path or plan mutation protocol directly.

After each normal or throwing invocation, the producer calls
`releaseCanvas(at:)` exactly once and makes any later invocation of that staged
callable invalid. After the last occurrence, no closure or capture record may
remain in the semantic result that is eligible for publication. A refusal
recovery later re-expands the current root and repeats layout and drawing in a
new `.deriving` attempt; it does not retain or replay the refused closure or
plan and does not publish a new semantic revision when the rederived semantics
are unchanged.

Each `withPath` supplies the body with the same active context on which
`withPath` was invoked and a new Path with no current point and no subpath.
`move(to:)` starts a new open subpath and makes the point current. Consecutive
moves before any `addLine` replace the current one-point subpath atomically and
do not increase live point or subpath counts; only the latest point is
snapshotted. A move after a subpath has at least two points reserves one new
point and one new subpath boundary before changing state.
`addLine(to:)` without a current point throws `.invalidPathState` and changes
nothing. Zero-length segments are preserved; a one-point or empty subpath
contributes no raster segment but remains an explicit boundary for
deterministic snapshots.

Every successful mutating call is atomic. Capacity exhaustion appends no point
or boundary and preserves the prior path. Calling `withPath` while another
`withPath` is active on the same context throws `.reentrancyViolation` before
acquiring or resetting storage. `withPath` resets and releases all live
construction storage on normal or throwing exit.

### Stroke snapshot and plan

`stroke` validates style and path state, then reserves one record and all point
and subpath storage before copying or uniquely transferring anything. A path
with no nonzero segment is valid and records one canonical no-op stroke so
operation order remains explicit. On success the immutable snapshot contains
the complete ordered geometry and boundaries. Later Path mutation cannot alter
it. Each call appends one plan record in painter order.

If the closure throws `DrawingError`, or GiftUI detects any local failure, the
entire drawing attempt is invalid. The producer releases the active callable,
calls `workspace.discard()` exactly once after acquisition, resets the
workspace, and exposes no plan. No stroke from any Canvas in that attempt
reaches an operation sink. The public source surface admits no other thrown
error type.

### Coordinate resolution and lowering

For each snapshot, drawing checked-adds the Canvas resolved surface origin to
every local point. Overflow aborts the whole plan. It carries the Canvas origin
and translated logical point values consistently; consumers MUST NOT translate
twice. The normalized header carries the inherited SPEC-008 clip. Canvas
bounds do not intersect or replace that clip.

Each snapshot lowers to one `straightLineStroke` call at the Canvas scope's
position in the complete SPEC-008 painter stream. Points and subpath boundaries
remain ordered and exact. Duplicate points never imply a boundary. Split
operations are nonconforming if cap, join, endpoint, or order meaning changes.

Before semantic publication, `CanvasRenderProducer.preflight` validates the
complete plan, translated geometry, attempt limits, the checked sum of ordinary
SPEC-008 and stroke operations, and the immutable host-configured sink-capacity
lower bound. It does not inspect or borrow an endpoint sink. Only a successful
plan and exact preflight header permit publication and candidate allocation.

Inside the later single `SynchronousFrameEndpoint.offer`,
`CanvasRenderProducer` repeats the immutable ordinary/drawing traversal,
constructs one combined `RenderPlanHeader`, requires equality with the
pre-publication `expectedHeader`, compares the actual sink capacity with the
already-proven counts, and successfully completes the Canvas preflight
extension's full `drawingPlan.summary` comparison before `begin`. It then
streams one painter-ordered sequence and successfully completes the Canvas
streaming extension's full summary comparison before `finish`.
An actual capacity smaller than the startup-validated lower bound is
`.invariantViolation`, not ordinary exhaustion. After `begin`, a `false`
straight-line-stroke call is also `.invariantViolation` and triggers exactly
one SPEC-008 `discard`. During a successful call the sink consumes every
borrow synchronously and may retain only backend-owned derived
pixels/spans/tiles/transfer data after acceptance.

The canonical recording transcript adds the following event at the Canvas
position between SPEC-008's existing events:

```text
stroke(rgb, width, cap, join, origin, clip,
       points[0..<pointCount], subpaths[0..<subpathCount])
```

The combined header's `operationCount` equals fill operations plus positioned-
glyph groups plus straight-line strokes. A canonical no-op stroke remains one
operation and one transcript event.

### Startup gates

RFC-002 B2 structural validation receives a host-owned workload declaration
containing maximum Canvas occurrences, greatest simultaneously live Path
points/subpaths, greatest line width, total submitted strokes, total
snapshotted points/subpaths, ordinary SPEC-008 operations, and total normalized
operations. It checked-
compares each value to `DrawingLimits`, verifies the selected workspace reports
at least those limits, verifies `ordinaryOperations + submittedStrokes` fits
both `RenderLimits.maximumOperations` and the configured sink-capacity lower
bound, and, for static profiles, validates callable-case and capture-byte
limits. Any missing, overflowing, zero, or insufficient fact rejects startup.

The first-party workload declaration MUST be derived from the approved
SPEC-001 Signal Analyzer configuration before that application may claim
drawing conformance. Approved SPEC-001 and SPEC-015 now supply the normative
application and host workload; SPIKE-004's conservative 820-segment fixture
remains independent feasibility evidence. Artificial contract fixtures use
smaller limits to exercise every equality and first-excess boundary.

Separately SPEC-004 must resolve `rasterPresentation` with straight-line-stroke
operation coverage, extent, clip, encoding, derived payload, in-flight storage,
one-shot lifetime, and host policy. Both gates pass before the first cycle.
Drawing capacities MUST NOT be added to SPEC-004's closed fields, and
capability success MUST NOT repair a failed B2 comparison.

## State / Lifecycle

```text
SPEC-009 deriving
  -> laid out -> invoking -> plan complete -> preflighted
  -> semantic publication -> candidate allocation -> offered once -> reset
                 \-> failure -> plan discarded -> semantic dirty -> reset
```

The closure is released immediately after its invocation and always before
semantic publication. The plan is released after accepted or refused offer and
no later than cycle finalization. A pre-publication drawing failure follows
SPEC-009's pre-publication rule: it preserves already-applied mutation effects,
publishes no semantic revision or candidate, marks semantics dirty, and
requests one coalesced `.semanticDirty` wake. Refusal after successful
publication retains only SPEC-009 presentation intent; later paced recovery
re-expands, lays out, and invokes a new closure once in a new derivation.

## Capability Requirements

No new public capability exists. Missing semantic stroke support fails
SPEC-004 resolution; insufficient producer construction capacity fails B2.
Portable clients do not branch, omit strokes, or inspect target identity.

## Backend Requirements

Every MVP backend must consume the complete canonical header, ordered points,
and subpaths synchronously and reproduce width, caps, joins, color, order, and
clip. Unsupported native round behavior is not a fallback permission. Concrete
scan-conversion, tiling, and derived-storage algorithms belong to backend
integration, but their observable coverage and encoding are fixed here.

Logical pixels are unit squares with integer upper-left coordinates. Coverage
is binary and is sampled at each pixel center `(x + 1/2, y + 1/2)`; boundary
points are inside. Implementations MAY use doubled integer/rational arithmetic
instead of fractions and MUST produce the same set of covered centers without
antialiasing or alpha.

For positive width `w`, the canonical stroke region is defined as follows:

- each nonzero segment contributes the closed perpendicular-distance region
  within `w / 2` whose projection lies between its endpoints;
- `.butt` adds nothing beyond an open subpath's first and last nonzero segment;
  `.round` unions a closed radius-`w / 2` disk at those endpoints;
- `.round` joins union the same disk at each vertex between adjacent nonzero
  segments;
- `.miter` joins use the exterior intersection of the two offset segment
  edges, with a fixed miter limit of ten times `w / 2`; an intersection beyond
  that limit uses the closed bevel triangle between the two exterior offset
  corners. “Exterior” is the side of the vertex not already covered by both
  adjacent segment bodies. Failure to represent the bounded calculation is an
  invariant/configuration failure, never a bevel fallback;
- same-direction collinear segments and exact parallel reversals add no join
  region beyond their segment bodies. Zero-length segments do not supply a
  tangent or join. A subpath containing no nonzero segment covers nothing for
  either cap.

A pixel is emitted only when its center is in that region and in the inherited
half-open clip `[minX, maxX) x [minY, maxY)`. Canvas bounds never participate.
Opaque painter order is exact replacement: each later covered operation
overwrites the prior pixel. Raster intermediates MUST use sufficient widened
integer or exact-rational range for every startup-admitted extent and width;
runtime wrap, saturation, or floating-point tolerance is nonconforming.

Encoding is exact. RGBA8888 stores `(red, green, blue, 255)`. RGB565 uses
checked integer round-to-nearest conversion
`r5 = (red * 31 + 127) / 255`, `g6 = (green * 63 + 127) / 255`, and
`b5 = (blue * 31 + 127) / 255`, then stores
`(r5 << 11) | (g6 << 5) | b5` most-significant byte first. Shared golden masks
and encoded-byte vectors therefore have zero pixel and zero channel tolerance.

The normative vector corpus MUST include horizontal, vertical, diagonal,
single-point, repeated-point, zero-length, acute/obtuse/right-angle,
same-direction, reversal, miter-limit fallback, odd/even width, butt/round cap,
miter/round join, negative/outside-Canvas, every clip edge, empty clip,
overlap/painter-order, and RGB boundary values `0`, `1`, `127`, `128`, `254`,
and `255`. Full-surface and tiled backends MUST produce identical masks and
encoded bytes for that corpus.

## Error Handling

| Local error | condition | origin | scope | containment |
| --- | --- | --- | --- | --- |
| `invalidValue`, `invalidPathState` during drawing derivation | `.invalidValue` | `.rendering` | `.activeCycle` | `.contained` |
| checked geometry `arithmeticOverflow` | `.arithmeticOverflow` | `.foundation` | `.operation` | `.contained` |
| `capacityExhausted`, `operationCapacityExhausted` during drawing derivation | `.capacityExhausted` | `.rendering` | `.activeCycle` | `.contained` |
| `invalidScope` | `.invalidPhase` | `.rendering` | `.activeCycle` | `.safetyNotProven` |
| `invalidPhase` | `.invalidPhase` | `.rendering` | `.activeCycle` | `.safetyNotProven` |
| `reentrancyViolation` | `.reentrancyViolation` | `.rendering` | `.activeCycle` | `.safetyNotProven` |
| idle combined-sink `sinkRefused` during offer | `.nonRetryableRefusal` | `.rendering` | `.candidateFrame` | `.contained` |
| Canvas extension completion mismatch or drawing/combined-stream `invariantViolation` | `.invariantViolation` | `.rendering` | `.runtime` | `.safetyNotProven` |

Detection precedence is normative. Startup validates limit construction,
static callable coverage, B2 workload sufficiency, then SPEC-004 capability.
Within one drawing attempt the producer checks, in order: active-workspace
reentry; `.deriving` phase and source scope; Canvas occurrence count and exact
identity coverage; invocation in painter order; nested-Path reentry; each Path
mutation's state and live capacity; each stroke's style and path state; plan
stroke, point, and subpath reservations; translated geometry; normalized-
stroke count; combined SPEC-008 operation count; configured sink-capacity
lower bound; and immutable-plan consistency. It returns the first visible
failure and performs no later check that could invoke client code.

All pre-publication failures discard the incomplete plan, preserve applied
mutation effects, mark semantics dirty, and request one coalesced later
derivation. They never silently wrap, truncate, drop a stroke, substitute a
style, trap for ordinary exhaustion, or publish partial output. An idle sink
refusal and any offer-time contract violation occur after publication and
follow SPEC-009 refusal/invariant handling; they do not dirty or roll back the
published semantic revision.

During combined production, a Canvas preflight completion mismatch is detected
only after the sole preflight traversal has visited every scope and before
`begin`; no sink lifecycle call occurs. A Canvas streaming completion mismatch
is detected after the sole streaming traversal and before `finish`; the
producer calls `discard()` exactly once. Both map as the invariant row above.

## Performance Requirements

Construction, snapshot, validation, and lowering are linear in admitted
points, subpaths, and strokes. The independent fixture supports at least 820
segments as feasibility evidence, while production capacity is derived from
approved SPEC-001 and the approved version of SPEC-015's host workload.
Evidence reports closure,
construction, snapshot, lowering, operation, raster, point/stroke bytes, peak
simultaneous workspace, stack, heap, flash, and linked-size deltas separately.

The static drawing producer MUST allocate zero heap bytes and introduce no
reflection, `Any`, task, thread, exception, Objective-C runtime, or hidden
complete-frame pixel buffer. Generated capture storage, live Path storage,
sealed plan storage, combined render workspace, backend raster workspace, and
post-acceptance derived storage MUST be measured separately; reporting only
their sum is insufficient.

On every supported compiler, `DrawingLimits` MUST occupy no more than 20 bytes,
`StaticCanvasLimits` exactly 4 bytes, `SubpathRange` exactly 4 bytes,
`DrawingPlanSummary` exactly 10 bytes, `StraightLineStrokeHeader` no more than
40 bytes, `DrawingProductionError` exactly 1 byte, and `DrawingPlanResult` no
more than 12 bytes. None may contain a reference, existential, closure,
dynamically growing collection, or pointer whose lifetime contributes to its
meaning. The static capture union and plan workspace are explicitly excluded
from these value ceilings and instead MUST equal or remain below their
host-validated configured byte bounds.

## Compatibility

There is no prior approved Canvas API. These declarations are the MVP source
contract, not SwiftUI compatibility. Internal plan packing, workspace layout,
and borrowing implementation are not ABI or persistent formats.

The focused completion-seam amendment is a source-breaking package-SPI change.
Every `RenderPreflightExtension` and `RenderStreamingExtension` conformer MUST
implement the exact `complete()` requirement; no default implementation is
provided. The ordinary non-Canvas `RenderProducer.produce` declaration and
public Presentation source remain unchanged.

## Testing Requirements

Provide `scripts/contracts/run-spec-012.sh` for macOS dynamic/static and
hardware-free Raspberry Pi ARMv6/nRF52840 compile/link modes. Recording tests
cover closure count/size, the exact typed-throws Canvas and `withPath` source
shape, context/path scope escape rejection, outer-context overlapping-access
rejection, move/line state, stroke-mutate-stroke reuse of one Path, multiple
subpaths, zero-length geometry, snapshot isolation, both overloads, and round
and default styles.

Semantic/layout fixtures record the exact `visitPrimitive` event, identity,
zero-child leaf, present-proposal/absent-axis measurement, frame expansion,
resolved bounds, inherited clip, and absence of hit/text/ordinary-paint output.
Cycle fixtures cover pre-publication invocation, release-before-publication,
whole-attempt discard, throwing-exit cleanup, dirty recovery, refusal
re-expansion without a new semantic revision, exact identity-keyed concrete
payload staging, exclusive bridge references from the semantic-result adapter,
and cross-profile equality.

Combined render fixtures cover exact header totals; fill/glyph/stroke painter
order; no-op strokes; local-to-surface overflow; outside-Canvas geometry;
inherited clips; actual-sink capacity disagreement; begin, finish, and discard
call counts; preflight and streaming completion call counts; missing final
zero-stroke Canvas and final point/subpath summary disagreements; completion
failure before `begin` and before `finish`; and borrowed-address nonretention.
Raster fixtures exercise the
complete normative coverage/encoding corpus with zero mask and byte tolerance
on the RGBA8888 framebuffer and RGB565/tiled reference consumers.

Boundary fixtures exercise every `DrawingLimits`, `StaticCanvasLimits`,
SPEC-008 combined-operation, configured sink, invalid-state, invalid-phase,
scope, reentrancy, and invariant edge in normative detection order. Static
fixtures inspect generated callable IDs, distinct repeated-occurrence capture
records, greatest-case union size, unsupported-capture rejection, complete
switch coverage, generated `_giftUIInvokeCanvas` dispatch, rejection of
unlowered closure-based Canvas expressions in production images, cleanup,
allocation count, symbols, value sizes, stack, RAM, flash, and linked-size
deltas. Package-interface fixtures construct `DrawingPlanSummary` and
`StraightLineStrokeHeader` from their non-owning producer/profile modules and
verify exact field preservation, and compile both completion-result cases plus
both exact extension-protocol completion requirements on all four profiles.

## Acceptance Criteria

- [ ] **DR-001:** Exact public declarations and the typed-throws
  `withPath { context, path in ... }` stroke-mutate-stroke source form compile
  for all MVP profiles; illegal outer-context access, Path copy, and Path
  escape examples fail compilation.
- [ ] **DR-002:** Canvas emits exactly one typed primitive event, has
  `Body == Never`, preserves exact structural/layout/render identity, resolves
  present proposal axes and zero absent axes, and emits no child, hit, text,
  glyph, or ordinary paint event.
- [ ] **DR-003:** Each occurrence is called once in pre-publication
  `.deriving`, after complete layout, with exact size and the frozen revision;
  the identity-keyed profile adapter is the only package client of the
  non-returning Canvas invocation bridge, its callable is released before
  publication, and refusal recovery obtains a new callable only by re-expanding
  the root.
- [ ] **DR-004:** Snapshot fixtures prove later Path mutation cannot alter an
  earlier stroke and all explicit subpaths are preserved.
- [ ] **DR-005:** The combined recording sink receives one begin/finish pair,
  exact total header counts, and exact fill/glyph/stroke style, point, boundary,
  origin, clip, no-op, and painter-order transcripts across profiles; complete
  plan-summary equality is proven after preflight traversal and before begin,
  and again after streaming traversal and before finish.
- [ ] **DR-006:** RGBA8888 framebuffer and tiled RGB565 fixtures match every
  normative coverage and encoding vector with zero differing pixels or bytes.
- [ ] **DR-007:** Every validation/capacity edge fails in the specified order,
  produces the exact SPEC-003 mapping, and applies the correct pre-publication
  dirty or post-publication refusal/invariant disposition.
- [ ] **DR-008:** Startup fixtures independently fail and pass the complete B2
  workload/plan/combined-operation/static-capture proof and SPEC-004 semantic
  capability gate; no drawing capacity appears in the capability snapshot.
- [ ] **DR-009:** The sink retains no borrowed address after return; accepted,
  refused, and failed attempts retain no plan or closure beyond their specified
  lifetime.
- [ ] **DR-010:** Static generation assigns complete nonzero callable IDs,
  stores distinct bounded inline captures for repeated occurrences, rejects
  unsupported, over-limit, or unlowered production Canvas expressions at build
  time, dispatches through the generated Canvas invocation bridge, and never
  falls back to a retained escaping closure.
- [ ] **DR-011:** Static fixtures exercise concrete typed `DrawingError`
  throwing and cleanup, allocate zero heap bytes, and exclude `any Error`,
  allocator, reflection, task, thread, exception-runtime, and Objective-C
  symbols.
- [ ] **DR-012:** All normative value sizes meet their ceilings and resource
  evidence separately reports captures, live Path, plan, render, raster,
  derived storage, stack, RAM, flash, and timing.
- [ ] **DR-013:** Import-graph tests preserve the stated module ownership,
  keep backends independent of `GiftUIDrawing`, and prove portable Canvas code
  contains no runtime-profile, capability, backend, platform, or target check;
  emitted package interfaces expose the two exact nonfailing value
  constructors and no closure-returning Canvas lookup.

## Implementation Notes

SPIKE-004's copy-to-plan and unique-range sealing strategies are both viable.
Its C arena is evidence, not the production Swift contract.

SPIKE-007 proves the shared storage premise relevant to Canvas: retaining a
captured escaping Swift closure across a committed-record lifetime preserves an
allocator path even when the enclosing record is noncopyable, while a generated
finite tagged callable with bounded typed captures compiles and links without
that allocator path. The Spike's zero-argument action callable is not evidence
that Canvas's corrected typed-throws, two-`inout` `withPath` signature
compiles.

### SPIKE-008 evidence

SPIKE-008's first run found that the original captured-outer-context source
form overlapped the modifying `withPath` access and that untyped throws required
unsupported `any Error` storage in Embedded Swift. This revision responds by
passing the active context into the `withPath` body and using typed
`throws(DrawingError)` throughout the public surface.

The tracked rerun compiles the corrected declarations and generated bounded
callable on macOS and in the hardware-free nRF52840 Embedded Swift image. It
exercises stroke-mutate-stroke reuse of one scoped Path, concrete typed throws,
and normal/throwing cleanup on macOS. Captured outer-context access, borrowed-
Path consumption, and Path escape fail compilation on both compilers.

The executable nRF52840 image retains ARMv7E-M hard-float attributes, zero
configured heaps, and no candidate-introduced `any Error`, reflection,
Objective-C, task, thread, exception-runtime, or allocator symbols. Relative
to the configuration-equivalent baseline it adds 400 linked flash bytes and 0
linked RAM bytes (26,180 and 6,016 bytes total respectively). Those values are
bounded fixture evidence, not production capacity or cost measurements. No
board was flashed or operated.

## Open Issues

No unresolved architectural issue remains. The maintainer explicitly approved
the focused completion-seam correction on 2026-09-12; T5.2-T5.5 may resume at
the SPEC-008 producer boundary through the active implementation plan.

The previously approved 2026-09-12 source correction adds the non-returning
invocation bridge, exact profile-staging realization, and package value
constructors that close the T2.1 and T3.2 implementation blockers without
changing accepted ADR ownership or lifecycle decisions.
SPIKE-008 records corrected macOS and hardware-free nRF52840 evidence for the
declaration, ownership, typed-throws, ABI, heap, and linked-symbol portions of
DR-001 and DR-011. Full cross-profile conformance remains an implementation-
stage obligation under the Testing Requirements and Acceptance Criteria.

## Deferred and Follow-up Work

- [SPIKE-008](../spikes/spike-008-spec-012-exact-canvas-declarations.md)
  records both the negative evidence that caused this source-contract
  correction and the successful corrected-fixture rerun. It remains evidence
  only and does not define this contract or authorize implementation.

Richer drawing and retained paths remain outside the accepted MVP scope.

## References

- [Bounded RFC-014 implementation sequence](../iterations/iteration-003-review/rfc-014-implementation-plan.md).

- [SPEC-012 Implementation Plan](../implementation-plans/spec-012-implementation-plan.md)
- [SPEC-012 Conformance Report](../conformance/spec-012-conformance.md)

- [SPEC-012 Implementation Plan](../implementation-plans/spec-012-implementation-plan.md)
- [Scoped Path and Plan Storage Implementation Design](../implementation-designs/spec-012-scoped-path-and-plan-storage.md)
- [Static Canvas Lowering Implementation Design](../implementation-designs/spec-012-static-canvas-lowering.md)
- [Combined Render Traversal Implementation Design](../implementation-designs/spec-012-combined-render-traversal.md)
- [PROPOSAL-006](../proposals/proposal-006-canvas-path-stroke-drawing.md)
- [RFC-009](../rfcs/rfc-009-canvas-path-stroke-drawing-architecture.md)
- [ADR-028](../adrs/adr-028-post-layout-canvas-derivation-and-cycle-local-plan.md)
- [ADR-029](../adrs/adr-029-scoped-transient-path-snapshot-semantics.md)
- [ADR-030](../adrs/adr-030-canonical-normalized-straight-line-stroke-operation.md)
- [ADR-031](../adrs/adr-031-bounded-canvas-failure-and-startup-gate-integration.md)
- [SPEC-009](spec-009-execution-cycle-and-frame-handoff.md)
- [SPIKE-004](../spikes/spike-004-canvas-path-plan-feasibility.md)
- [SPIKE-007](../spikes/spike-007-static-action-storage-feasibility.md)
- [SPIKE-008](../spikes/spike-008-spec-012-exact-canvas-declarations.md)
