---
id: RFC-002
feature: giftui-mvp-architecture
title: GiftUI MVP Layered Architecture
status: draft
authors:
  - Yauheni Lychkouski
created: 2026-08-14
updated: 2026-12-30
proposal:
  - PROPOSAL-007
  - PROPOSAL-003
related_rfcs:
  - RFC-013
  - RFC-001
  - RFC-003
  - RFC-004
  - RFC-005
  - RFC-006
  - RFC-007
  - RFC-009
  - RFC-010
  - RFC-011
related_adrs:
  - ADR-005
  - ADR-006
  - ADR-007
  - ADR-008
  - ADR-009
  - ADR-010
  - ADR-013
  - ADR-014
  - ADR-017
  - ADR-019
  - ADR-021
  - ADR-023
  - ADR-028
  - ADR-029
  - ADR-030
  - ADR-031
related_specs:
  - SPEC-002
  - SPEC-003
  - SPEC-004
  - SPEC-005
  - SPEC-006
  - SPEC-007
  - SPEC-008
  - SPEC-009
  - SPEC-011
  - SPEC-013
  - SPEC-014
  - SPEC-015
related_future_work:
  - FW-004
  - FW-005
  - FW-009
  - FW-010
  - FW-016
  - FW-017
  - FW-063
  - FW-069
related_explorations: []
related_spikes: []
supersedes: []
superseded_by: []
target_milestone: MVP
---

# RFC-002: GiftUI MVP Layered Architecture

## Static integration

**Post-MVP draft amendment · 27 December 2026.** For the new Host the
maintainer chose one Static runtime on macOS, Raspberry Pi 1 Linux and
nRF52840 Zephyr. This changes the integration matrix, R5, runtime
dependencies and validation in the [Host draft](rfc-013-external-application-and-backend-integration.md#static-runtime-scope).
The earlier design at `7fdf9549` in this file prioritized profile equivalence.
The closed MVP retains its original scope.

Use one bounded realization of the portable semantics. Keep application
code independent of storage and platform. Owners may specialize backing,
generated inputs and dispatch without a runtime selector. Check the
Static graph for unnecessary runtime dependencies and hidden allocations.
Run shared behavioral and failure fixtures on all three targets. Keep
runtime-derived identities, state and graphics behavior intact.

The change reduces the number of runtime variants during redesign but
requires porting the Pi path. Review a successor to ADR-006 and affected
ADR-026, module and owner contracts before adoption. The
[transition record](../reviews/rfc-013/q06/static-runtime.md) identifies
source and evidence gaps. This draft leaves accepted contracts in force.

## Client and framework composition — 2026-12-23

**Draft direction for [RFC-013 Q03](rfc-013-external-application-and-backend-integration.md#client-composition-and-declarative-ui).**
The November public assembly proposal preserved one place to validate
dependencies. Its term *target host* could make a reusable preset responsible
for constructing a client's domain graph. The maintainer assigned that work
exclusively to client code after the [subscription review](../reviews/rfc-013/q03/client-composition.md).
Read the historical composition-root and B2 rows below with these two scopes.

| Scope | Permitted construction and dependencies |
| --- | --- |
| Client executable and its integration code | Construct the client graph and choose UI configuration. Import public GiftUI products, declare root state and actions, and supply authorized UI device bindings. Keep repositories, acquisition, subscription adapters, business services and their shutdown here. |
| Reusable Host, presets and platform adapters | Assemble and validate UI participants, workload, resources and granted platform access. Operate on generic UI contracts. No dependency on client factories, application executors' domain services, subscription slots or the existence of an acquisition source. |
| Frontend and authoring tools | Implement UI state locations, bounded updates, observation and action dispatch. Generated UI code follows the same dependency rules. Only client-authored behavior chooses concrete application collaborators. |

Review an external consumer twice with identical UI requirements and
different data architectures. Reject a required domain slot even if hidden
in a protocol, callback, generic constraint, manifest or generated file.
Check each Static integration. Retain the precise lifetime and dependency
audit at the UI boundary. SPEC-002/015 and ADR-001/038 require reconciliation
before adoption. No change to their approved authority follows here.

## RFC-013 companion amendment — 2026-11-28

**Draft amendment, reopened by explicit maintainer instruction:** “you can
proceed with updating other related RFCs - putting them into draft state.”
The maintainer separately directed that related ADRs remain unchanged until
RFC acceptance. The prior approved revision
is recoverable with `git show 87490c93f792170891a21fad8446c8e93639bb33:docs/rfcs/rfc-002-giftui-mvp-layered-architecture.md`.
The new draft does not revoke accepted ADRs or change approved Specs. Those
remain the implementation authority. This amendment is post-MVP under accepted
PROPOSAL-007, not an expansion of the historical MVP milestone below.

### Public assembly and integration boundary

Recommend focused typed public assembly and extension contracts shared by presets
and independent consumers. Portable presentation continues to import only
`GiftUI`. Public integration covers device bridges, exact application resource
binding and a required Platform Execution Binding with one standard wake path.
Bind normalized input independently for the sources required by the profile
and workload. The [Q03 decision](rfc-013-external-application-and-backend-integration.md#q03-composition-decision)
preserves the current SPEC-015 input requirement. Concrete public
names/signatures and product selection follow Specification review; neither a
stable foreign binary ABI nor one package per board/profile combination is
selected.

**Q01 · 29 December 2026.** Under [product response C](rfc-013-external-application-and-backend-integration.md#product-response-after-return)
the reusable Host takes no residual product policy at construction and
requests no product decision during execution. The caller acts on the
returned outcome. Review the current SPEC-015 `residualPolicy` role and
its construction edges under ADR-038 before changing the approved graph.
The MVP policy dependency described below remains the current baseline.

**Q01/Q03 · 29 December 2026.** [Client errors](rfc-013-external-application-and-backend-integration.md#client-errors-at-integration-boundaries)
stay in client code even when a client adapter runs inside a UI step.
The proposed Runtime and Host interfaces require no client error type,
opaque error payload or client error handler. Retain the current SPEC-013/015
transport until the affected contracts are amended.

**Q03 · 29 December 2026.** Apply [application independence](rfc-013-external-application-and-backend-integration.md#application-independence)
to the reusable Host, Backend and Input. The [MVP review](../reviews/rfc-013/q03/client-composition.md#проверка-независимости-от-analyzer)
found Analyzer workload checks and a panel calibration justified by specific
control positions. Keep product acceptance at the integration boundary.
Validate UI and device limits for each assembly and calibrate touch against
the panel. Retain the MVP guarantees below and review SPEC-001/015 before
moving any checks.

**Q02 · 29 December 2026.** The product or its runner invokes
[synchronous `start()`](rfc-013-external-application-and-backend-integration.md#startup-authority-and-service)
on the authorized context. Assembly and scheduler registration can precede
that call without activating the Host. A runner preserves any early work
signal until it can schedule service. Under [Q02 option A](rfc-013-external-application-and-backend-integration.md#stop-intent-during-startup)
the product or runner retains stop intent outside Host until the call
returns. On success it can request stop before granting any UI step.
The same boundary applies to a preset and an explicit assembly.

**Q02 public entry · 29 December 2026.** Under the
[Host entry decision](rfc-013-external-application-and-backend-integration.md#public-lifecycle-entry),
prefer bindings that prevent overlapping mutable access. Where a call
can reach the boundary safely, reject invalid nested entry before invoking
an owner. An active callback can signal stop without calling service or
teardown recursively. Check the actual signal path and its lifetime on
Static before selecting a Swift representation.

**Q02 delivery · 29 December 2026.** [Platform integration](rfc-013-external-application-and-backend-integration.md#shutdown-delivery)
owns delivery of the serialized service turn. The common notification
requires no acknowledgement. Verify that a sleeping owner can receive
shutdown and that the execution path stays available through retirement.
Host does not supervise the product loop.

**Q01 and Q03 · 29 December 2026.** [Clock dependencies](rfc-013-external-application-and-backend-integration.md#clock-dependencies)
belong to the selected consumers. Platform Execution supplies wake delivery
and serialized access even in an event-only configuration. Host Core needs
no session clock. Integration checks time scales only where participants
exchange values for comparison.

**Q01 and Q03 · 28 December 2026.** Under [RFC-013](rfc-013-external-application-and-backend-integration.md#opportunity-and-device-progress)
the product or runner schedules UI work and enforces any frame rate cap.
The client owns measurement rates and buffering before admission. In the
working composition Backend and Input arrange progress with the platform.
A preset can supply a runner that combines deadlines. Host Core coordinates
session effects. One [Host notification](rfc-013-external-application-and-backend-integration.md#scheduler-notification)
distinguishes `.ui` from `.shutdown`. Both use `service()`. Keep the single
Runtime requester and its reason set intact. Check scoped access,
registration and retirement for the actual bindings under ADR-038. Current
SPEC-015 target obligations remain in force.

**Q03 · 29 December 2026 · option A.** The [public assembly operation](rfc-013-external-application-and-backend-integration.md#public-assembly-operation)
keeps validation, construction and verification together for both preset
and explicit inputs. Integration authors can supply components through
their typed contracts without wiring the validator to the factory.
Activation still requires `start()`.

**Q03 · 29 December 2026.** Under [participant access after assembly](rfc-013-external-application-and-backend-integration.md#participant-access-after-assembly),
the concrete assembly supplies verified session bindings to Host Core.
It can also supply instances with only the operations a particular loop
needs. The assembly arranges their lifetime. Host Core and portable views
need no dependency on those external interfaces. A driver can conform
directly. Check exclusive access and last use across both routes even
when the public interfaces share no types.

**Q03 · 29 December 2026 · construction dependencies.** Under
[RFC-013](rfc-013-external-application-and-backend-integration.md#construction-dependencies),
typed inputs and concrete factory order express required dependencies.
Keep suppliers, consumers, backing, derived configuration origins and
lifetimes reviewable, including callbacks and foreign adapters. Check
activation wiring and operational calls separately. The target B2 boundary
requires no second representation of the topology. The module import
constraints of ADR-007/008 remain independent and unchanged.

The proposed boundary inventory below is a review map, not a certified 18-role
mask. SPEC-015's *HostComponentGraph* rules require exact selected symbols and
inputs before implementation. No new role or upward edge is approved.

| Proposed public binding | Supplier → consumer | ADR-038 treatment / outstanding check |
| --- | --- | --- |
| Declarative UI | client-authored root, declared state and actions → Frontend | Preserve identity, bounded admission and lifetime of UI access. Client services stay outside the framework assembly graph. |
| Exact text package | product-selected package → validator and endpoint/resource consumers | Preserve textResourcePackage origin in derived endpoint configuration; prove last-consumer lifetime; public access change, not a new semantic owner |
| Runtime backing | product/preset storage → selected runtime factory | Record actual runtimeProfile origin and every borrowed backing; wrapper must not erase origins |
| Normalized input | external adapter → standard admission operation | Call-time submit is operational if arguments supplied only at call time; required bound callback/backing remains a constructor input and needs explicit edge review |
| Wake integration | platform binding → wakeRequester, runtime admission notification | Keep one typed binding; distinguish installation/construction from operational notifications, exact identity/lifetime through quiescence |
| Source bridge/display | product-owned handle/transport → selected adapter/endpoint factory | Trace all required handle, callback, staging and configuration origins; external resource not representable in existing role model is an amendment question, not an omitted edge |
| Capability declarations and setup outcomes | portable declarations → integration adapter → capability owner, then assembly results → application integration | Review [setup reporting and import direction](#portable-ui-declarations). Retain snapshot lifetime and binding checks on the integration side. |

Acceptance evidence: a separately built consumer first assembles a preset,
then substitutes an input source through public APIs, keeps the same screen,
and reaches its intended action through the one non-reentrant wake binding.
It also binds compatible exact metrics/raster resources. An in-repository
package-access fixture is insufficient. Static assembly remains bounded,
allocator-independent under its inherited guarantees; no registry is required.

Alternatives: retain package-only integration (fails independent consumer);
export all internals (unbounded compatibility surface); recommend focused
owner contracts. Review remains open for exact edges and minimal export closure.
Affected owners: ADR-007/008/038 and SPEC-002/005/009/015; unchanged until their
respective acceptance gates.

[Maintainer answers and amendment routing](../reviews/rfc-013/answers-and-companion-amendments.md)
record the current review scope. The retained sections below describe the
prior design; where this amendment proposes a difference, it remains a candidate
until RFC review, ADR acceptance and the affected Spec gates.

### Modeled presentation in tests

**Q03 · R6-07 · 29 December 2026.** Under [RFC-013 option B](rfc-013-external-application-and-backend-integration.md#deterministic-replay-across-bindings),
the test assembly can expose a display control to its runner. The test
target alone can establish modeled eligibility for a committed revision
of its own live surface. The runner cannot set eligibility on a physical
target. A recording alone establishes no presentation evidence.

This proposed extension concerns how B16 obtains eligibility on a test
surface. B10 still carries observations through the ordinary input path.
Keep provenance checks at observation, submission and seal, cancellation
of stale sequences and Runtime-only dispatch. The control belongs to the
test integration. Host Core and portable UI have no dependency on it.
The physical rules below remain in force pending ADR-033 and
SPEC-009/011/014/015 review.

### Portable UI declarations

**Q04 · 30 December 2026.** The application supplies its root view and
controls navigation through its view hierarchy and state. A change from
dashboard to details uses the same root integration. The [Host boundary](rfc-013-external-application-and-backend-integration.md#root-view-and-navigation)
requires no screen identity, registry or navigation request. The earlier
screen examples at `d6678549` describe application behavior.

**Q04 · client boundary · 30 December 2026.** A condition such as
`if showHistory` reflects application state. It says nothing about the
importance of history to the product or the availability of graphics
operations. Portable UI declares behavior by using components. GiftUI
provides no runtime graphics availability query, availability wrapper or
client implementation switch in this design. [Selection](rfc-006-capability-system-architecture.md#q04-adaptive-and-strict-components)
belongs to the stack even when an external event changes the branch.
Cover declared uses across supported states before activation, including
an initially hidden branch. A permitted fallback is reported during setup.
An unmet need fails setup. See [Q04 outcomes](rfc-013-external-application-and-backend-integration.md#declared-needs-and-setup-outcomes).

**Q04 maintainer decision · 2026-12-29 · Option C for declarations.**
Preserve the [SPEC-002 public contract](../specs/spec-002-portable-foundation.md#public-contract).
The UI author selects a component and adopts its documented behavior and
permitted implementations. Frontend prepares the available requirements
before [Assembly Validation](rfc-013-external-application-and-backend-integration.md#ui-requirements-and-conditional-use).
Simple UI with sufficient evidence needs no handwritten inventory.

Compiler-inferred `Body` and typed child positions can supply hints.
Containers with `Body == Never` still need explicit rules for their
children if using this technique. Preserve multiplicity and distinguish
simultaneous uses from alternatives. A type alone cannot establish
instance arguments, the active branch, geometry or resource entitlement.
The application or component supplier provides any necessary bounds that
Frontend cannot derive. For example, a chart translates an application
sample limit into a drawing bound covering all supported states. The
sample model stays in the application.

The [isolated Swift experiment](../reviews/rfc-013/q04/public-contract.md#опыт-со-структурой-типов)
used a static protocol requirement with a default implementation. It
demonstrates type-directed access without running a body. It does not
prove compile-time generation or authorize a change to the `View` protocol.
Compare a framework witness with generated metadata under SPEC-006,
including opaque returns, unknown wrappers and Static costs.

**Q04 reporting · 30 December 2026.** At `5c6736ca` Q03 included an
independent report and Q04 considered a public façade. The maintainer
deferred both to [FW-069](../future-work/fw-069-capability-inspection.md) for the
first tool needing inspection. The integration translates declarations
and reports setup outcomes without reimplementing selection. Neither
`GiftUI` nor `GiftUICapabilities` needs to import the other. Keep snapshot
access, validated workload bindings, raw probe
observations and diagnostic provenance out of the portable types. Do not
re-export resolver types through aliases or generic constraints.

Requiring integration authors to repeat all component policies risks
drift. Requiring full inference leaves opaque components and value-dependent
costs uncovered. [Option C](../reviews/rfc-013/q04/public-contract.md#граница-декларации-требований-ui)
requires neither a universal View protocol extension nor code generation.
Verify compiled dependencies, public signatures and adapter round trips.
Placement, exact exposure and any new dependency edge remain subject to
SPEC-002/004/006/015 review. No target or dependency is added here.

## Summary

This RFC proposes that GiftUI own a narrow, backend-independent pipeline from
declarative UI semantics through runtime expansion, proposal-based layout, and
a normalized render plan. Backends consume the render plan and translate it
into target mechanics; display-controller drivers and transports remain below
the backend boundary. The separate capability-system lifecycle must fit these
boundaries, but this RFC does not define capability physical ownership,
vocabulary, inputs, results, resolution, propagation, consumption, policy,
absence behavior, diagnostics, or the MVP catalogue.

The central boundary is:

```text
declarative view
    -> semantic/runtime graph
    -> resolved layout
    -> backend-neutral render operations
    -> backend
    -> surface or display target
    -> driver
    -> OS, HAL, and hardware
```

GiftUI semantics therefore remain owned by GiftUI. Backends own rendering and
presentation, while sibling platform/input adapters normalize device events
for runtime admission. Neither interprets `View`, `VStack`, `Button`, state,
identity, or reconciliation. Hardware drivers own controller and transport
mechanics, but do not become GiftUI backends merely because they can display
pixels.

The target integration coordinates presentation eligibility with its sibling
physical-input path. It provenance-stamps presentation-coupled input when the
corresponding physical presentation is eligible and otherwise drops it before
runtime admission. Core validates provenance again at admission and cancels
affected pointer sequences rather than retargeting stale input; device health
does not become portable GiftUI semantics.

This RFC is an integrating layered-architecture decision cluster, not a claim
that every MVP feature architecture or public contract is complete. It can be
reviewed and approved independently because it fixes cross-layer ownership,
dependency direction, and integration seams without selecting the separately
governed observable reference-state or Canvas/path/stroke architectures.
[PROPOSAL-005](../proposals/proposal-005-observable-reference-state.md) and
[PROPOSAL-006](../proposals/proposal-006-canvas-path-stroke-drawing.md) begin
those required feature lifecycles. The Canvas lifecycle has since produced
approved [RFC-009](rfc-009-canvas-path-stroke-drawing-architecture.md) and
accepted [ADR-028](../adrs/adr-028-post-layout-canvas-derivation-and-cycle-local-plan.md)
through [ADR-031](../adrs/adr-031-bounded-canvas-failure-and-startup-gate-integration.md),
which establish its architecture. Specifications or implementation that depend
on its exact public contract remain blocked only on an approved drawing
Specification.

These architectural choices have approved design consensus. Approval does not
define final public APIs, authorize package restructuring, or authorize
implementation; accepted ADRs and approved Specifications remain required.

## Context

[PROPOSAL-003](../proposals/proposal-003-giftui-mvp-architecture-establishment.md)
accepts the need to establish GiftUI's MVP architecture before proof-of-concept
migration or substantial framework feature work. For the current integration, validate one substantially shared
Signal Analyzer presentation across these Static targets:

- macOS with a Static runtime;
- Raspberry Pi 1/Linux with a Static runtime and framebuffer/PiScreen output;
- nRF52840/Zephyr with a Static runtime and TFT output.

[RFC-001](rfc-001-signal-analyzer-application-architecture.md) and its accepted
ADRs establish the application boundary: portable Signal Analyzer Presentation
may depend on approved GiftUI client contracts, while each target host selects
the runtime, backend, display, input, scheduling, and hardware integrations.
They do not establish GiftUI's internal architecture.

The existing proof of concept already supplies useful evidence:

- `GiftUI` contains portable declarations, geometry, traversal, render
  operations, and shared semantic behavior;
- `GiftUIRuntimeStatic` supplies bounded storage beneath portable declarations;
- the static runtime emits render operations into a caller-provided sink
  without requiring an allocated display list;
- framebuffer and RGB565 renderers consume backend-independent operations;
- Linux platform targets own framebuffer, input, and OS integration;
- an ILI9341 display target is separate from the RGB565 renderer;
- shared host conformance tests exercise portable behavior.

Those structures and the legacy documents in References are feasibility
evidence, not architectural input or authority. Existing code and product
names do not select the maintained boundaries. After this architecture passes
its approval gates, the proof of concept will be revised and fitted to the new
boundaries through downstream Specifications and migration work.

## Requirements

### R1 — Portable declarative semantics

The architecture MUST provide one portable, SwiftUI-inspired client model for
the Signal Analyzer's required composition, layout, rendering, interaction,
state, and drawing surface. Portable view declarations MUST NOT expose a
renderer, operating system, display controller, transport, or hardware type.

### R2 — Semantic ownership

View expansion, structural identity, state lifetime, invalidation,
reconciliation, environment propagation when introduced, lifecycle, and
semantic event dispatch MUST be owned above the backend boundary. A backend
MUST NOT evaluate `body`, interpret container semantics, own application
state, or dispatch client actions directly.

### R3 — Backend-neutral layout

Measurement and placement semantics MUST be backend-independent. MVP layout
MUST support the proposal/measurement model needed by the Signal Analyzer and
MUST NOT require a general-purpose constraint solver.

### R4 — Narrow render boundary

Resolved UI MUST lower to a compact backend-neutral render representation.
The MVP representation MUST cover opaque rectangles, text, the limited
Canvas/path strokes required by the analyzer, clip or damage geometry needed
by supported backends, and hit-region correlation where required. It MUST NOT
expose semantic view or container types to backends.

### R5 — Static viability

Portable semantics MUST be shared across all three targets.
Target specialization MAY change storage, composition, dispatch, and render-plan
materialization, but MUST NOT create a second semantic UI framework or require
a separate portable Signal Analyzer hierarchy.

### R6 — Explicit bounds and failures

Every static-path storage obligation introduced by the architecture MUST have
a fixed, generated, or caller-supplied bound and deterministic exhaustion
behavior. The architecture MUST permit direct render-operation emission so a
static target is not forced to retain an unbounded render tree or display list.

### R7 — Integration ownership

Platform, backend, display-controller, input-device, OS, RTOS, and HAL
mechanics MUST remain below portable semantics. A platform preset MAY compose
these facilities, but MUST NOT become their architectural owner or a generic
bucket that permits upward dependency leaks.

### R8 — Capability-system boundary

Any capability-system integration selected by the separately governed
capability lifecycle MUST preserve this RFC's dependency direction and MUST NOT
expose concrete backend, platform, driver, OS, RTOS, or hardware identity to
portable application code. RFC-002 does not require every layer to contribute
capability facts and MUST NOT define physical capability ownership, vocabulary,
inputs, results, resolution, propagation, consumption, policy, absence
behavior, diagnostics, or the MVP catalogue.

### R9 — MVP proportionality

Implementation required by this architecture MUST remain traceable to the
Signal Analyzer or to validation of an MVP stack. Boundaries MAY preserve
future extensibility, but unused backends, effects, solvers, drivers, or a
comprehensive capability catalogue MUST NOT be required for MVP completion.

### R10 — Testable contracts

Each architectural boundary MUST be testable without requiring the complete
runtime-by-backend-by-platform-by-device Cartesian product. Connected-hardware
claims MUST remain distinct from host, simulator, compile, and hardware-free
evidence.

## Constraints

- The supported Linux board is Raspberry Pi 1 using
  `armv6-unknown-linux-gnueabihf`, framebuffer rendering, and PiScreen.
- The supported Nordic target is `nrf52840dk/nrf52840` using Embedded Swift,
  Zephyr, and a TFT display path.
- The nRF52840 path cannot require heap allocation, reflection, unrestricted
  existentials, unbounded collections, desktop concurrency facilities, or
  runtime backend discovery.
- The Signal Analyzer ingests up to 80 transitions per second but presents at
  four frames per second; invalidations may therefore be coalesced.
- MVP rendering is limited to opaque RGB colors, text, backgrounds, and the
  straight-line waveform drawing surface in `docs/iterations/iteration-001-mvp.md`.
- Hardware scrolling, readback, shadows, alpha compositing, images, advanced
  paths, and native-widget projection are not MVP implementation requirements.
- Existing source compatibility is desirable but secondary to accepted
  architecture. No public ABI stability is established for the proof of
  concept.
- Logical ownership and prohibited imports MUST be enforced by an acyclic
  Swift target/module graph and dependency tests. The MVP distribution MUST
  use one Swift package containing multiple targets; a logical layer MAY use
  one or more targets. A target MUST NOT combine responsibilities when doing
  so introduces a prohibited dependency or makes an ownership boundary
  untestable. Alternative post-MVP package and distribution topologies are
  captured in FW-016.
- The active runtime profile, component graph, and layer implementations are
  immutable for an assembled MVP stack. Runtime device presence and failures
  are operational state handled through the run-cycle and failure contracts,
  not configuration mutation in this RFC.
- MVP layout and Canvas geometry use checked integer coordinates, dimensions,
  and scalar arithmetic. Fractional, floating-point, or fixed-point geometry
  is outside current scope and captured in FW-005.

## Proposed Design

### Swift package, product, target, module, and layer terminology

This RFC uses SwiftPM terms distinctly:

- A **Swift package** is the distribution and manifest boundary described by
  one `Package.swift` file.
- A **product** is a named library or executable that the package exposes to a
  client or host. A product is backed by one or more targets.
- A **target** is a SwiftPM build unit with declared source and target
  dependencies. The MVP package contains multiple library, executable, and
  test targets as needed by its supported platforms.
- A **module** is the compiler/import namespace produced by a Swift or Clang
  target in the MVP graph. This RFC writes `target/module` when the build-unit
  and import-boundary aspects are both relevant.
- A **logical layer** is an architectural responsibility boundary. It is not a
  package, product, target, or module by definition; its responsibilities may
  be implemented by one or more targets while preserving the required import
  direction.

For MVP distribution, GiftUI uses exactly one Swift package. That package
contains multiple targets and exposes the products needed by portable clients,
the Static runtime, backends, platform integrations, and supported hosts. Exact
product and target names remain downstream Specification work, except that the
portable client module and product remain named `GiftUI`.

### 1. Logical layers and dependency direction

The proposed architecture has seven vertical responsibility layers. The
separate capability-system lifecycle governed by RFC-006 must integrate with
this dependency graph without reversing it, but its physical ownership and
internal structure are outside this RFC:

```text
Application and target host
              |
              v
GiftUI public declarative API
              |
              v
Semantic runtime and state
              |
              v
Proposal-based layout and geometry
              |
              v
Backend-neutral render plan
              |
              v
Backend and raster/native implementation
              |
              v
Display/input driver and transport/OS/HAL
```

Dependencies point toward contracts and portable semantics, never from
portable layers toward concrete integrations. A target host is the composition
root and is allowed to depend on all selected components.

RFC-006 owns whether the capability system uses a dedicated target, which
vocabulary or resolution mechanism it provides, and how results reach approved
consumers. RFC-002 requires only that those choices preserve this import
partial order: a portable or foundational contract must not import a runtime,
backend, platform, driver, OS/RTOS, HAL, or concrete integration merely to
describe an assembled stack, and concrete contributors must not acquire
upward dependencies on their consumers.

Environmental operations needed by an approved feature or runtime contract
must be supplied explicitly by the target host through the narrowest owning
contract. This RFC rejects ambient platform lookup and upward imports, but it
does not establish a universal Service catalogue or require a dedicated
Service package before a concrete consumer justifies one. RFC-007 and FW-009
preserve that postponed generalization.

Logical ownership is enforced at the narrowest dependency boundary that needs
compiler or import-test protection. For the MVP, distinct Swift targets and
modules inside the single GiftUI distribution package provide those
boundaries. A logical layer does not receive a separate package merely because
it is a layer, and the MVP does not split GiftUI into multiple packages.
Static specialization may erase runtime call overhead, but it may not reverse
the source-level import graph or move responsibilities into a target that
requires forbidden imports. FW-016 preserves post-MVP reconsideration when
distribution, versioning, toolchain, dependency, or measured build needs
justify a different topology.

`GiftUI` is the physical portable declaration module and the sole import
required by portable Presentation code, not an umbrella that re-exports
runtime, layout, render, backend, or integration implementations. `GiftUI` owns the
lowest portable values that must be shared by declarations and their
consumers: checked geometry/scalars, backend-neutral input values, and public
semantic declaration vocabulary. These values may use package-scoped
implementation detail, but they introduce no upward dependency. Hosts import
additional products explicitly.

### 2. Physical contract ownership and module DAG

The following physical ownership makes the cross-layer contracts acyclic.
Names other than the stable client module `GiftUI` are candidate maintained
module names; Specifications may refine a name or split an implementation
family without changing the listed owner or dependency direction.

| Contract family | Physical contract owner | Allowed dependency direction |
| --- | --- | --- |
| Public declarations, checked geometry/scalars, and normalized input values | `GiftUI` portable leaf module | Imports no runtime, layout, render, backend, platform, driver, OS/RTOS, HAL, or concrete capability implementation |
| Structural/action identity, state-slot association, invalidation, hit maps, and semantic routing | `GiftUISemanticCore` | Depends on `GiftUI`; exposes no backend or integration type |
| Exact font-resource, font-instance, and glyph identities plus the canonical metrics/shaping and raster-resource view contracts | `GiftUITextResources` | Depends only on `GiftUI` portable values; imports no layout, render, runtime, backend, platform, driver, concrete resource package, or font implementation |
| Layout proposals, semantic-child adapter, measurement/placement results, and hit geometry | `GiftUILayout` | Depends on `GiftUI` and `GiftUITextResources`; the runtime adapts semantic children to this consumer-owned contract, so layout does not import a runtime or render implementation |
| Render operations, references to text-resource identities, and one-shot ordered sink contracts | `GiftUIRenderCore` | Depends on `GiftUI` and `GiftUITextResources`; imports no layout, semantic-runtime, backend, platform, or driver implementation |
| Cycle/frame identity, frame envelope, admission, and synchronous handoff results | focused execution contract governed by RFC-004 | Depends on portable values and `GiftUIRenderCore`; the runtime and backends depend on it rather than on each other |
| Cross-layer failure facts and composition-policy seam | focused failure contract governed by RFC-005 | Remains below its producers and coordinators; exact target placement follows RFC-005 without importing a concrete runtime or integration |
| Capability-system integration seam | Physical ownership governed by RFC-006 | Any resulting contract placement must preserve the partial order and must not require portable or foundational code to import concrete contributors or higher consumers |
| Runtime execution | `GiftUIRuntimeStatic` | Depends on `GiftUI`, semantic, layout, render, execution, failure, and other separately approved cross-feature contracts; imports no concrete backend |
| Backend frame consumption and surface contracts | `GiftUIBackend` | Depends on render, execution, failure, and portable geometry contracts; imports no semantic runtime |
| Raster, display-target, driver, and transport contracts | Narrow consumer-owned integration modules | Dependencies continue downward from render/backend to display target, controller, and transport/HAL; no upward semantic imports |
| Target host or preset | Composition root | May depend on all selected modules; exports no new portable semantics |

The critical import partial order is therefore (an arrow means “depends on”):

```text
target host
    |-> Static runtime
    |       |-> GiftUISemanticCore -> GiftUI
    |       |-> GiftUILayout -------> GiftUITextResources -> GiftUI
    |       |-> GiftUIRenderCore ---> GiftUITextResources -> GiftUI
    |       |-> execution ----------> GiftUIRenderCore
    |       \-> failure contract
    |-> GiftUIBackend
    |       |-> execution / failure
    |       \-> GiftUIRenderCore ----> GiftUITextResources -> GiftUI
    |-> selected font package ------> GiftUITextResources
    |-> input adapter -> execution + GiftUI
    \-> raster/display -> GiftUIBackend -> driver -> transport/HAL
```

The diagram omits secondary downward imports and the capability-system edges
governed by RFC-006. Any such edges must fit this partial order without causing
a portable or foundational contract to import a concrete contributor or
higher consumer. In particular, the runtime may import layout and render
contracts directly, while platform input adapters import only `GiftUI`
normalized event values plus the
execution admission contract. No arrow points from a portable contract toward
a concrete implementation.

### 3. Cross-layer contract matrix

The matrix below records the approved boundary obligations without selecting
final Swift declarations. The design consensus has been extracted into
accepted governing ADRs: a downstream Specification may refine
names, representations, capacities, and visibility, but may not reverse
ownership, extend lifetime, introduce an unbounded static obligation, or
change failure direction without further architecture review.

The visibility classes used here are:

- **Client API** — imported by portable application Presentation code;
- **Host API** — used by the target composition root, never by portable views;
- **Framework SPI** — shared between GiftUI modules
  but not intended as ordinary application surface;
- **Integration SPI** — implemented by backends, platforms, drivers, or HALs;
- **Tooling** — build-time or diagnostic consumption only.

Exact access control, target names, and representation remain Specification
work within the physical owners and partial order established above.

#### Contract meaning and authority

| ID | Producer -> consumer | Contract payload or operation | Semantic authority and prohibited knowledge |
| --- | --- | --- | --- |
| B1 | Portable application declaration -> semantic runtime | Root `View` declaration, fixed child composition, ordered modifiers, primitive semantic values, and client actions | `GiftUI` physically owns the declaration vocabulary. GiftUI client semantics are authoritative. Declarations expose no runtime profile, backend, platform, driver, OS, RTOS, HAL, or hardware identity. The runtime may evaluate declarations but may not reinterpret target mechanics as client semantics. |
| B2 | Target host -> assembled GiftUI runtime | Static runtime, component implementations, capacities, approved cross-feature configuration inputs, explicit consumer-owned environmental contracts, and product policy | The Host assembles the UI infrastructure. Client code assembles the application. Portable views and lower components neither discover implementations nor mutate the assembled graph. |
| B3 | Semantic runtime -> layout subsystem | Semantic child access through the `GiftUILayout`-owned adapter contract, structural identity needed for caches, proposed size, layout-relevant environment, intrinsic-measurement requests, and bounded workspace | The runtime owns semantic identity and staged state; `GiftUILayout` owns its input/output contract plus measurement and placement rules. Layout receives no backend, surface, pixel-format, platform, or device knowledge and does not import a runtime implementation. |
| B4 | Target assembly font resource -> layout/text subsystem and exact-resource raster provider | One `GiftUITextResources`-owned exact resource-set identity exposed through compatible canonical metrics/shaping and raster-resource views, plus bounded caller-owned text, line, glyph, and shaping workspace | RFC-003 owns exact text authority and the dedicated shared contract module. The host supplies a concrete immutable resource package; layout consumes its metrics/shaping view, the positioned-glyph operation carries the same identity types, and the raster provider consumes its matching raster view. Layout owns text geometry; raster providers and backends may not translate identity types, remeasure, reshape, substitute a face, or change line placement. |
| B5 | Layout and semantic lowering -> render core | Resolved geometry, portable paint/drawing intent, positioned text, ordered opaque rectangle and line operations, clip/damage geometry where required, and stable resource identities | `GiftUIRenderCore` owns normalized operation meaning and transport. It receives no `View`, container, state-storage, reconciliation, hit/action map, platform handle, or concrete backend object. Runtime-owned hit geometry is a parallel revision artifact and never enters the render payload. |
| B6 | Render core/runtime coordinator -> backend SPI | Stable frame identity and provenance, frame offer, ordered render payload, resource references, coordinate/surface facts, and presentation request | RFC-004 owns frame transaction semantics. A backend executes and presents operations; it does not evaluate views, perform GiftUI layout, mutate semantic state, invoke client actions, or request semantic replay. |
| B7 | Backend -> rasterizer or memory-surface contract | Normalized drawing operations, clip/damage region, target pixel mapping, raster resources, and bounded pixel/tile workspace | Rasterization owns conversion to pixels, not GiftUI semantics or OS/device mechanics. Pixel quantization and storage format must not feed back into semantic measurement. |
| B8 | Backend/presentation adapter -> display-target contract | Surface geometry, native format, write region/window, pixel payload, submission identity, and presentation request | The backend owns presentation strategy and post-handoff recovery; the display target owns device-facing submission mechanics. Neither side owns semantic commit or action dispatch. |
| B9 | Display-controller driver -> transport/HAL implementation | Controller commands, address windows, borrowed or transferred byte buffers, timing requirements, GPIO/SPI/DMA operations, and transaction identity | The controller driver owns controller protocol and state. The transport/HAL owns bus, RTOS, interrupt, and vendor mechanics and imports no GiftUI semantic or render-operation types. |
| B10 | Platform/input driver adapter -> semantic runtime admission | `GiftUI`-owned backend-neutral pointer/touch value, logical coordinates, phase, bounded source/sequence identity, eligible physical-presentation provenance for presentation-coupled events, and bounded ordering metadata | Drivers own sampling, calibration, interrupts, evdev, or mouse records; a sibling input/platform adapter owns normalization and feeds the RFC-004 admission contract only after B16 presentation eligibility permits it. Input does not enter through the render-oriented `GiftUIBackend` SPI. The runtime validates provenance and sequence identity, owns pointer sequencing, hit testing, disabled-state enforcement, and semantic routing; producers never invoke client actions directly. |
| B11 | Semantic runtime -> portable client action/state boundary | Hit-test result, semantic action identity, ordered handler invocation, state mutation, invalidation, and resulting semantic revision | The runtime owns action ordering, reentrancy, state lifetime, and invalidation. Backends, drivers, environmental adapters, and diagnostics cannot mutate application state or dispatch handlers. The separate observable-state lifecycle must define the public state contract. |
| B12 | Selected components -> separately governed capability-system boundary | Any contribution payload, vocabulary, and resolution input are defined solely by RFC-006 | The integration must not require a contributor to import a higher consumer or unrelated concrete component. RFC-002 does not decide whether contributions, Traits, a resolver, or another mechanism exists. |
| B13 | Separately governed capability-system boundary -> approved consumers | Any result, propagation, policy, or absence behavior is defined solely by RFC-006 | The integration must not expose concrete backend, platform, driver, OS/RTOS, HAL, or hardware identity to portable application code or reverse this RFC's dependency direction. |
| B14 | Framework consumer -> explicit environmental contract | Only the operation required by an approved consumer, such as a host wake request or diagnostic submission | The consumer RFC or Specification owns the operation semantics. The host supplies the implementation; environmental code cannot mutate semantics, admit input directly, or become capability or policy authority. A shared Service abstraction is deferred by FW-009. |
| B15 | Any pre-handoff operational layer -> runtime failure boundary; any layer -> diagnostic support | Typed bounded failure fact, originating boundary/phase, stable cycle/frame/context identities, and optional diagnostic record | RFC-005 owns pre-handoff propagation and optional diagnostic observation. Post-handoff presentation facts remain below Core and cannot change logical-frame disposition. Diagnostics have no control-flow authority. |
| B16 | Presentation integration -> sibling physical-input admission gate | Committed frame provenance, backend-local presentation eligibility/health, and the minimum bounded source/sequence state needed to stamp eligible presentation-coupled input or invalidate a dropped sequence and resynchronize its source | RFC-004 owns the fail-closed coherence and sequencing rule. Target integrations coordinate presentation and physical input without deferring events for later retargeting, exposing device/transport failure as GiftUI semantics, rolling back committed state, replaying work, hit testing, or invoking handlers. |

#### Ownership, lifetime, and synchronization

| ID | Ownership and valid lifetime | Invocation and synchronization model |
| --- | --- | --- |
| B1 | Application view values are transient. The runtime owns any derived identity and persistent state separately; it must not retain borrowed declaration storage beyond its declared evaluation lifetime. | Runtime-directed synchronous evaluation inside a sealed cycle. |
| B2 | The assembly fixes the profile, participant bindings, capacities, configuration and environmental contracts for the session. Each owner keeps its backing valid through last access. | Verify actual construction dependencies and compatibility before activation. Admitted operations can change runtime state. Replacing a participant requires fresh assembly. Current ADR-038 and SPEC-015 still require the graph checks pending amendment. |
| B3 | Inputs are borrowed from cycle-stable semantic state. Layout results and hit geometry are owned by staged runtime/frame state for at least the lowering and hit-test lifetimes defined by RFC-004. Cache lifetime is explicit and cannot affect results. | Synchronous, deterministic measurement and placement within a cycle. Layout does not call a concrete backend or accept asynchronous mutation. |
| B4 | The host owns each concrete immutable font package for the assembled runtime lifetime. `GiftUITextResources` owns the shared identity and view contracts, not the assets. Text, line, glyph, and shaping workspaces are explicitly borrowed or caller-owned for a declared cycle/frame scope; no implementation may assume heap retention. | The assembled package exposes its canonical metrics/shaping view during deterministic layout-time resolution and its matching raster view during operation consumption. Raster acquisition may occur later but cannot translate the exact identity or change positioned geometry. Exact streaming/borrowing rules remain with RFC-003. |
| B5 | Resolved values are cycle-stable. Operations and their borrowed resources are valid only during the synchronous one-shot sink call and cannot be retained or replayed by the backend. The separate runtime-owned hit map outlives every input routed against its committed revision. | Ordered emission after layout. Producers cannot concurrently mutate staged semantics or resources while operations are consumed. Hit-map publication follows RFC-004 but is not operation-sink traffic. |
| B6 | Every first-party MVP backend consumes the one-shot ordered operation stream synchronously during frame offer. Before accepting, it reserves bounded capacity and retains or transfers only backend-owned derived pixel, transfer, or device data. Refusal retains nothing and makes no irreversible presentation effect. Once irreversible output begins, responsibility has transferred and the outcome is accepted. The coordinator may retain only constant-space latest-revision presentation intent after retryable refusal, never the refused payload. | Frame offer and logical commit-or-abort are synchronous. Retryable refusal requests a separately paced rederivation under a finite target policy. Presentation may continue asynchronously below the handoff boundary after acceptance; its outcomes do not re-enter Core to alter frame disposition or call semantic code. |
| B7 | Backend or caller owns bounded raster scratch, tiles, and surfaces. Borrowed operation/resource data is valid only for the declared draw call; caches have explicit assembly/frame lifetime and cannot change output. | Synchronous operation execution for the MVP path unless a later backend contract explicitly transfers ownership. Raster work cannot race semantic or layout mutation. |
| B8 | Buffer and pixel-payload ownership is explicit per submission: borrowed data must complete synchronously; asynchronous submission requires transferred or independently stable storage for its backend-local lifetime. | Submission may complete synchronously or asynchronously. Downstream completion and failure remain local to presentation recovery, input gating, and optional diagnostics. |
| B9 | Driver owns controller state and transaction metadata. Buffer ownership is borrowed for synchronous transfer or explicitly transferred until completion; interrupt code may retain only declared stable tokens/storage. | Transfers may be synchronous, DMA-driven, interrupt-driven, or polled. Asynchronous effects feed only lower-layer state, presentation/input coordination, or optional diagnostics; they never callback into semantics. |
| B10 | Raw platform records remain below the adapter. Normalized presentation-coupled events carry eligible physical-presentation provenance and are copied or moved into a bounded admission queue and then into one sealed cycle batch. Hit regions used for routing belong only to the authoritative committed semantic/layout revision; historical hit maps are not retained for stale input. | Producers may be asynchronous or interrupt-driven; runtime consumption is serialized at the next admission boundary. Provenance is revalidated before batch membership. Equal-order, drop/cancel, and coalescing rules must be deterministic. |
| B11 | Runtime owns action maps, bounded per-source pointer-sequence state, captured stable action identities, and state slots for their declared lifetime. Client handlers receive only public MVP values whose lifetime cannot expose runtime storage unsafely. RFC-002 defines no public `Binding` type or binding lifetime contract. | Dispatch is serialized within the active cycle. Reentrant external input is queued for a later cycle and provenance-validated again; dropped phases cancel their pointer sequence. Down captures only an enabled action; release requires the same current hit identity and enabled state before handler invocation. |
| B12 | Ownership and lifetime of any capability-system input are governed by RFC-006. RFC-002 requires only that the seam not retain a concrete higher-layer consumer or create an upward import. | Invocation and synchronization are governed by RFC-006 and must fit the immutable assembled component graph. |
| B13 | Ownership and lifetime of any capability-system result are governed by RFC-006. | Consumption must not require portable application code to probe concrete contributors or target identity. |
| B14 | The host owns each concrete environmental adapter for the assembled runtime lifetime. Tokens and pending requests have the bounds and lifetime defined by their consumer contract; diagnostic payloads are copied or synchronously consumed. | Calls originate at the boundary defined by the owning consumer. Wakeups and asynchronous completions re-enter through bounded admission rather than arbitrary callbacks. |
| B15 | A cycle owns its bounded pre-handoff failure accumulator until disposition. Diagnostic sinks may consume synchronously or copy bounded records. Backend-local post-handoff health retains only the provenance its local policy needs. | Control-flow failure propagation is synchronous through handoff. Post-handoff diagnostics are best effort and never block correctness or alter committed frame state. |
| B16 | The target presentation/input integration owns bounded local eligibility and health state for the accepted frames it advances, plus the bounded source phase and sequence identity needed to invalidate a dropped sequence, discard its orphaned phases, and regain physical synchronization. No Core completion queue or deferred-input queue is required for that state. | Presentation completion may be asynchronous, but the integration locally sequences it with physical input, provenance-stamps events known to correspond to an eligible presentation, and otherwise drops them. A later down uses a distinct sequence identity so Core clears older capture; no later phase from the invalidated sequence is retargeted. |

#### Failure, bounds, visibility, and conformance evidence

| ID | Failure and static-bound obligation | Intended visibility | Minimum independent evidence |
| --- | --- | --- | --- |
| B1 | Unsupported portable-profile operations are absent at compile time or return an explicit bounded failure; declaration expansion and state/action capacity exhaustion are deterministic. | Client API plus framework SPI for evaluation | Compile the same portable Signal Analyzer hierarchy on all Static targets; compare expansion order, identity, state lifetime, action results, and overflow fixtures. |
| B2 | Invalid component combinations, missing required approved contracts, or insufficient capacities prevent runtime start with bounded validation output. Full Signal Analyzer startup additionally requires RFC-006's single `rasterPresentation` family to resolve successfully; B2 structural validation and capability resolution are distinct, conjunctive gates. | Host API | Assembly fixtures for all three Static configurations, plus negative fixtures proving prohibited or under-capacity graphs fail before cycles begin independently of RFC-006 capability resolution. |
| B3 | Layout returns complete geometry or a structured failure; it never exposes partial geometry as complete. Bounds cover traversal depth, nodes, proposals, caches, hit regions, coordinates, and arithmetic overflow. | Framework SPI | Backend-free layout fixtures for all MVP containers/modifiers and Signal Analyzer geometry, including identical cross-target results and every capacity edge. |
| B4 | Unsupported input, identity or package mismatch, incompatible metrics/raster views, workspace exhaustion, malformed resources, and numeric overflow follow RFC-003/RFC-005; no adapter or fallback may silently translate identity or change geometry. | Client API for text request; `GiftUITextResources` framework/host/tooling SPI for identity, packages, layout, and raster providers | Golden canonical text geometry, package integrity, compile-time dependency checks, bounded workspace exhaustion, and exact-face raster-provider conformance proving the same identity reaches metrics, positioned operations, and raster lookup. |
| B5 | Operation or resource exhaustion fails explicitly; an ordered stream is never silently truncated. Bounds cover operation payload, clip depth, paths/segments, resources, and identifiers. Hit-map capacity is a B3/B11 runtime obligation, not render storage. | Framework SPI | Golden one-shot operation sequences, recording-sink validation, malformed-resource tests, deterministic overflow at every sink boundary, and instrumentation proving no backend retains borrowed operations or resources. |
| B6 | Complete accepted handoff commits the logical frame; preparation failure or side-effect-free handoff refusal aborts it. Beginning irreversible presentation output requires an accepted disposition. Retryable refusal retains only constant-space latest-revision presentation intent, triggers separately paced rederivation without effect or payload replay, and follows a finite terminal policy. Post-handoff presentation failure never changes that disposition or rolls back semantic state. Backend-owned downstream slots and presentation data are bounded. | Integration SPI | Recording/checking backend contract suite, refusal-before-effect checks, pending-intent coalescing and retry-exhaustion fixtures, effect/action non-replay checks, post-handoff fault injection after irreversible output, and derived-presentation-data lifetime instrumentation. |
| B7 | Unsupported operations, invalid resources, clipping/coordinate overflow, tile/surface exhaustion, and pixel conversion failures are explicit frame-attempt outcomes. Scratch, cache, tile, and surface storage are bounded on static targets. | Integration SPI | The same golden operations through recording, host pixel-surface, framebuffer, and RGB565 tile implementations, with bounds and guard-region checks. |
| B8 | Invalid geometry/format, insufficient reserved capacity, or synchronous submission refusal prevents handoff acceptance only before irreversible presentation output. Once output begins, disconnection, partial presentation, and downstream failure are bounded local health/recovery conditions after responsibility transfer. | Integration SPI | Fake display-target fault injection plus Raspberry Pi and nRF52840 connected-display evidence proving refusal has no irreversible effect, output begins only after responsibility transfer, and post-handoff behavior preserves local presentation/input coherence. |
| B9 | Bus/controller timeout, invalid state, short transfer, and device failure update bounded backend-local health/recovery and may emit optional diagnostics; they do not reopen the frame transaction. Command, transfer, DMA, and interrupt queues are bounded. | Integration SPI | Controller fixtures over fake transports, transfer-boundary fault injection, input-gating checks, ELF/resource checks, and connected-device evidence without claiming semantics from hardware-free tests. |
| B10 | Malformed samples, coordinate overflow, stale provenance, queue exhaustion, dropped sequence phases, and unsupported event forms have deterministic drop/cancel/failure/diagnostic behavior. Event queues, batch size, source count, provenance, and identifiers are bounded. | Integration SPI feeding framework SPI | Adapter fixtures for mouse/host, evdev, and embedded touch; ordering, calibration, every overflow boundary, stale-revision races, sequence resynchronization, disabled-hit, and revision-correlation tests independent of a pixel backend. |
| B11 | Missing/stale captured action identity, changed release hit, disabled action, orphaned phase, handler failure, state-slot exhaustion, and reentrant input have explicit behavior; action/state slots, per-source pointer state, and queued invalidations are bounded. | Client API plus framework SPI | Cross-profile fixtures for revision changes during a press, identity change/removal, hit movement, state preservation/removal, disabled controls, ordered actions, reentrancy, coalescing, and deterministic exhaustion. |
| B12 | Failure, bounds, visibility, and evidence for capability-system inputs are governed by RFC-006. | Visibility governed by RFC-006 | Dependency tests prove that supplying any approved input does not add an upward or concrete cross-component import. |
| B13 | Failure, bounds, visibility, and evidence for capability-system results are governed by RFC-006. | Visibility governed by RFC-006 | Dependency tests prove that consuming any approved result does not expose concrete target identity to portable application code or reverse the module partial order. |
| B14 | Every approved environmental contract defines bounded failures, lifetime, and re-entry behavior; correctness never depends on diagnostic delivery. | Host API and the owning consumer SPI | Consumer-specific deterministic fakes and target adapters; no common Clock/Scheduler/Sink catalogue is required by this RFC. |
| B15 | Every non-local failure is classified and propagated; context or diagnostic exhaustion cannot replace the primary failure. Record width, context depth, secondary failures, and sink capacity are bounded. | Framework/integration SPI; Tooling for symbolization | Phase-by-phase fault injection across semantic, layout, render, backend, display, and transport boundaries, with and without a diagnostic sink. |
| B16 | Presentation-coupled input is stamped and forwarded only when its physical presentation is eligible; otherwise it is dropped and the affected pointer sequence is cancelled. No event is deferred for later retargeting. Local eligibility and source-resynchronization state are bounded with deterministic exhaustion behavior. | Integration SPI below framework admission | Presentation/input fixtures covering delayed completion, failure, recovery, rapid accepted frames, stale physical events, gating saturation, dropped down/move/up phases, orphan suppression, and targets that cannot claim interactive coherence. |

The evidence column identifies the smallest contract fixture for each boundary;
it does not replace the supported-configuration progression or connected-board
evidence required by the Testing Strategy.

### 4. Public declarative API

`GiftUI` remains the primary application import and owns portable declarations
such as `View`, `ViewBuilder`, fixed composition, `Text`, `Button`, stacks,
`Spacer`, the MVP state-facing property wrapper, modifiers, geometry, and
the narrow Canvas/path/stroke client surface.

A public `Binding` abstraction and controls or property wrappers that require
two-way bindings are not part of the Signal Analyzer MVP. RFC-002 neither
requires nor defines their ownership, lifetime, mutation, or invalidation
semantics; [FW-017](../future-work/fw-017-public-binding-abstraction.md)
preserves that post-MVP work.

The portable surface declares semantic intent. It does not declare frame
buffers, pixel formats, Qt objects, Linux descriptors, SPI transactions,
display windows, or controller registers.

Unsupported portable operations should be absent at compile time or fail through
an explicitly bounded contract; they should not be placeholder implementations
that trap only after deployment.

### 5. Semantic runtime and state

The semantic runtime owns expansion of transient view values into a form on
which identity, state, invalidation, layout, and event routing can operate. The
logical flow is:

```text
transient view declaration
    -> semantic traversal or graph construction
    -> structural identity and state-slot association
    -> persistent runtime state where the selected profile needs it
    -> invalidation and reconciliation
```

The runtime can traverse directly or use index-linked fixed-capacity
arenas, typed state slots, identified actions and caller-owned workspaces.
All targets preserve the same ordering, state lifetime, layout semantics,
render-operation order, hit testing, action dispatch, and deterministic
failure rules for portable views.

For MVP, complete-root reevaluation is acceptable. Partial subtree
reconciliation, transactions beyond what state consistency needs, animation,
and a retained lifecycle model are extension points, not required
implementations.

### 6. Layout and geometry

Layout is a distinct logical subsystem owned above rendering. It receives
semantic children, a proposed size, environment values relevant to layout,
and bounded cache/storage supplied by the selected runtime. It produces final
placements and hit-test geometry.

The baseline algorithm is proposal-based measurement and placement:

```text
parent proposal
    -> child measurement proposals
    -> measured sizes
    -> final placements
    -> resolved bounds and hit regions
```

MVP layout covers stacks, overlays, spacing, alignment, padding, frames,
spacers, intrinsic text/control sizes, and the fixed Signal Analyzer
hierarchy. Its geometry uses checked integer coordinates, dimensions, and
scalar arithmetic, including the MVP Canvas line operations. A generic
constraint solver is a separate optional facility and is not part of the MVP
dependency graph.

Layout geometry remains backend-neutral. Pixel quantization, rotation, stride,
color conversion, controller write windows, and physical transfer regions do
not influence semantic measurement. A backend may clip or damage resolved
geometry but may not recompute GiftUI layout semantics.

### 7. Backend-neutral render plan

After layout, GiftUI lowers semantic content and resolved geometry into a
small vocabulary of render operations. The proposed MVP vocabulary includes
concepts equivalent to:

```text
fill opaque rectangle
draw text run
stroke line path with opaque color and bounded stroke style
push/pop rectangular clip, if required by selected MVP backends
```

Exact cases, integer widths, ownership, and public visibility belong in a
later Specification. The representation carries what must appear and where;
it does not carry `View`, `VStack`, `Button`, state storage, or platform
handles.

The canonical IR is an ordered render-operation stream. The Static runtime
emits directly into a bounded backend or caller-provided sink.

No retained render tree is required for MVP. The operation vocabulary and its
producer/consumer boundary MUST nevertheless remain independent of direct
stream lifetime: frontend and layout code lower resolved content through the
same render-plan contract, while a future retained representation may become
an alternative internal producer of the ordered operations. Inserting that
producer MUST NOT require a new declarative, semantic-runtime, or layout
contract. Resource identities and operation meaning therefore cannot depend
on a particular backend object or on the array-versus-stream storage choice.
Keeping one canonical operation IR now minimizes static RAM, copying, code
size, and dual-representation conformance work. The retained-tree possibility
and its revisit triggers are captured in
[FW-004](../future-work/fw-004-retained-render-tree.md).

### 8. Backend SPI and implementations

The backend SPI consumes resolved frame information and ordered render
operations, then presents a frame. It should be decomposed by responsibility
rather than exposed as one protocol containing every future facility.

The MVP needs contracts equivalent to:

- surface size and pixel/coordinate mapping;
- frame begin, operation consumption, and frame end/presentation;
- opaque rectangle, text, and line-stroke support;
- damage or partial-write information only where an MVP backend needs it.

Input normalization is the sibling B10 integration seam rather than a method
on the render-oriented backend SPI. A combined platform preset may assemble
both, but that convenience does not merge their ownership.

Optional backend contracts are defined only when their governing feature and
capability lifecycles require them. A backend is not forced to provide
meaningless methods or runtime traps for facilities outside its contract.

Initial backend families are:

1. A reusable CPU raster path that converts normalized render operations into
   pixels without knowing Linux or a display controller.
2. A framebuffer backend that targets a `PixelSurface`-like memory contract.
3. A Linux integration that owns framebuffer mapping, stride and format
   discovery, presentation, and event-device adaptation.
4. An embedded display backend that rasterizes bounded rows or regions and
   writes them through a display-target contract.
5. Recording and checking backends used for contract tests.

A Qt backend is a future boundary-validation candidate, not an MVP
implementation requirement. Its first conforming mode should consume GiftUI's
render plan through QPainter or an equivalent rendering surface. Directly
mapping `Button` to `QPushButton` would introduce a second semantic runtime and
requires a separate future RFC.

### 9. Display drivers, input drivers, and HAL

An embedded display backend is not the display-controller driver. The backend
owns the conversion from GiftUI render operations to raster regions and
presentation strategy. A display-target contract owns device-facing concepts
such as dimensions, native pixel format, write windows, pixel transfer, and
optional readback or hardware scrolling.

Concrete ILI9341, ILI9486, ST7789, or other controller modules implement that
display-target contract. Transport implementations separately own SPI, GPIO,
DMA, timing, RTOS, or OS mechanics. The intended dependency flow is:

```text
embedded display backend
    -> display-target contract
    <- concrete controller driver
        -> transport/HAL contract
        <- Zephyr, vendor HAL, or OS transport
```

The same separation applies to input. GiftUI semantic input consists of
backend-neutral events and action routing. Touch-controller calibration,
sampling, GPIO interrupts, evdev records, and mouse events remain in drivers
or platform adapters that lower into those events.

### 10. Configuration and composition

A supported configuration is the combination of:

1. build constraints for Static;
2. selected component implementations and capacities; and
3. the immutable dependency graph connecting those components.

The implementations, capacities and dependency graph do not
change after the MVP stack is assembled. Runtime device presence, disconnects,
and failures are operational state below RFC-004's accepted handoff and may
produce optional RFC-005 diagnostics; they do not mutate the assembled
architecture or Core's committed frame. What those facts mean as capabilities
belongs to the separate capability-system lifecycle.

The Host assembles UI infrastructure. Prefer generic or generated
composition so unsupported combinations fail during compilation and
do not require runtime discovery.

Named platform products, when useful, are convenience presets. For example, a
Raspberry Pi preset may bind the Static runtime, Linux framebuffer backend,
evdev input, and Pi-specific GPIO adapter. It does not own their semantics and
must not be imported by portable views or GiftUI core modules.

### 11. Capability-system seam

Capability-system definition is outside this RFC.
[RFC-006](rfc-006-capability-system-architecture.md) owns physical contract
placement, vocabulary, contribution and resolution mechanisms, propagation,
consumption, absence behavior, policy relationship, diagnostics, and the MVP
catalogue. RFC-002 neither selects a capability target nor requires Traits, a
resolver, an effective snapshot, or a client projection.

This RFC supplies only the layering constraints that work must respect:

- capability work must not move semantic ownership into backends or drivers;
- portable code must not depend on concrete target identity;
- any participating module must remain within the approved partial order
  without importing a higher consumer or unrelated concrete integration;
- portable application code must not acquire concrete target identity through
  the capability seam; and
- capability mechanisms selected by RFC-006 must fit both the immutable,
  statically composed MVP stack and the shared portable client model.

No statement in this RFC about a component, format, operation, capacity, or
runtime profile should be interpreted as defining a capability type or
resolution rule.

### 12. Frame and event flow

The proposed serialized MVP flow is:

```text
platform input adapter
    -> backend-neutral input event
    -> hit test against runtime-owned resolved regions
    -> semantic action dispatch
    -> state mutation and invalidation
    -> coalesced view expansion/reconciliation
    -> proposal-based layout
    -> ordered render-operation emission
    -> backend rasterization/presentation
```

The runtime owns serialization, reentrancy rules, action ordering, and
invalidation. The host owns how its event loop or scheduler invokes that
runtime. Backends and drivers may report failures or input but may not mutate
application state directly.

[RFC-004](rfc-004-run-cycle-and-frame-transaction.md) focuses this flow into a
sealed run-cycle and frame-transaction model. Every first-party MVP backend
consumes the ordered operation stream once during synchronous frame offer; an
asynchronous presentation path may retain only backend-owned derived data.
This preserves the render-operation boundary without imposing a retained
display list or replay storage on any MVP profile.

## Module Responsibilities

| Logical module or family | Responsibility | Dependency impact |
| --- | --- | --- |
| `GiftUI` | Portable declarations, checked geometry/scalars, normalized input values, and sole import required by portable Presentation | Portable leaf module; imports no runtime, layout, render, backend, platform, driver, OS/RTOS, HAL, or concrete capability implementation and does not re-export those implementations |
| `GiftUISemanticCore` | Portable semantic traversal, identity, state, invalidation, reconciliation, hit-region, and action-routing contracts | Depends on the public declaration/geometry layer; imports no concrete runtime, layout implementation, renderer, or integration |
| `GiftUITextResources` | Exact font-resource, font-instance, and glyph identities; canonical metrics/shaping and raster-resource view contracts; compatibility and integrity facts shared by layout, render operations, raster providers, host assembly, and tooling | Depends only on `GiftUI`; contains no concrete font assets, discovery, cache policy, platform handles, backend selection, layout implementation, or raster implementation |
| `GiftUILayout` | Proposal-based measurement, placement, semantic-child adapter, cache contracts, resolved geometry, text measurement/positioning, and hit geometry | Depends on `GiftUI` and `GiftUITextResources`; owns the B3 consumer contract and imports no runtime implementation, render, backend, or platform integration |
| `GiftUIRenderCore` | Normalized operations, exact text-resource references, one-shot ordered sinks, bounded producer workspace, non-text resources, and frame metadata | Depends on `GiftUI` and `GiftUITextResources`; exposes no semantic view or layout implementation types to backends |
| RFC-004 execution contract module | Cycle/frame identities, admission, frame envelope, and synchronous handoff results | Depends on portable/render contracts; the runtime and backends depend on it without depending on each other |
| RFC-005 failure contract module | Cross-layer failure facts and composition-policy seam | Sits below producers and coordinators; imports no concrete runtime, backend, platform, or driver implementation |
| `GiftUIRuntimeStatic` | Profile-specific semantic storage and execution | Coordinates semantic, layout, render, execution, failure, and other separately approved cross-feature contracts; imports no concrete backend |
| `GiftUIBackend` | Frame acceptance, operation consumption, presentation, and surface contracts | Depends on render/execution/failure and portable geometry contracts; contains no application or semantic-runtime ownership and does not own input normalization |
| `GiftUIRaster` | Converts normalized operations into pixels or bounded tiles | Depends on backend/render and pixel-surface contracts, not Linux or a controller |
| Framebuffer backend targets | Present raster output to memory-surface contracts | Depend on render/raster and surface contracts, not a specific OS |
| Platform input adapter targets | Normalize mouse, evdev, or touch-driver records into `GiftUI` input values, apply target-local B16 presentation eligibility, and feed RFC-004 admission | Sibling of render backends; depend on portable input/execution contracts and target-local coordination, never semantic-runtime implementations |
| Linux integration targets | Own framebuffer mapping, discovery, presentation, evdev adaptation, and other Linux mechanics | Compose backend and sibling input contracts with OS adapters; never imported by portable GiftUI layers |
| Embedded display backend targets | Convert operations into bounded raster regions and display-target writes | Depend on render/raster, backend SPI, and display-target contracts |
| Display/input driver targets | Implement controller operations, calibration, and device input | Depend on device and transport contracts, not semantic GiftUI types |
| Transport/HAL targets | Own SPI, GPIO, timing, DMA, RTOS, and OS mechanics | Lowest integration boundary; import no GiftUI semantics |
| Target host/preset targets | Select the immutable runtime, capacities, backend, drivers, and event-loop integration | Composition roots may depend on every selected layer but export no new portable semantics |

Except for the stable client module `GiftUI`, the names above are candidate
maintained names. Downstream Specifications may refine names and target
grouping, or split an implementation family, while preserving the contract
owner, import partial order, and independently testable boundaries. A single
SwiftPM distribution package contains these MVP targets.

## Public API Impact

The proposed architecture preserves `import GiftUI` as the portable client
surface. It does not approve exact API spellings. Later Specifications are
expected to define:

- portable `View`, builder, primitive, container, modifier, state, and drawing
  contracts required by the Signal Analyzer;
- the compile-time boundary between portable APIs and platform-only conveniences;
- profile-neutral semantic behavior and deterministic bounded failures;
- which backend/render/device protocols are public, package SPI, or internal;
- how a target host supplies configuration without exposing it to view code.

Existing proof-of-concept declarations and implementations will be evaluated
against those contracts and revised, moved, or replaced as needed. Current
names and source placement create no compatibility presumption and do not
influence the new dependency graph.

No stable public ABI is proposed for MVP. Public source compatibility should
be measured and migration notes supplied for renamed, moved, or restricted
APIs.

## Capabilities Impact

Capability-system definition is not part of this RFC. This architecture only
requires RFC-006's selected integration to preserve the module partial order,
avoid upward or concrete cross-component imports, and keep target identity out
of portable application code. Physical ownership, vocabulary, inputs, results,
resolution, propagation, consumption, catalogue, policy, and absence behavior
belong to RFC-006. Delegated environmental operations remain with their
approved consumer contracts. RFC-007 preserves a
possible shared foundation but is paused through FW-009. Until RFC-006 passes
its gates, RFC-002 must not be read as Capability authority.

For full Signal Analyzer startup, the host must pass both this RFC's B2
structural assembly validation and RFC-006's resolution of the one admitted
`rasterPresentation` family. B2 does not become a capability catalogue:
required input, state, component presence, approved contracts, and capacities
remain structural validation concerns unless RFC-006's fixture-driven gate
separately admits a semantic Capability family.

## Backend Impact

Backends will consume a normalized render plan instead of the semantic view
graph. This keeps them replaceable and makes recording, framebuffer, Linux,
embedded-display, and future painter-style backends comparable at one
boundary.

Existing proof-of-concept backend, platform, display, input, and simulator code
must be fitted to the approved target boundaries rather than used to derive
them. Downstream migration work will move, split, adapt, or replace that code;
proof-of-concept product names carry no ownership or compatibility authority.

No additional production backend is required solely to prove the abstraction.
The MVP's Linux framebuffer and nRF52840 display paths are materially different
enough to validate it, with the macOS host and recording backends providing
faster development evidence.

## Static / Embedded Impact

The architecture deliberately supports static composition around the same
contracts:

- compile-time selected runtime, render pipeline, backend, and drivers;
- fixed, generated, or caller-owned state, graph, layout, hit-region, render,
  event, and tile storage;
- direct render-operation sinks when retaining a display list is wasteful;
- typed actions and state slots instead of mandatory closures, strings, `Any`,
  reflection, or runtime discovery;
- bounded traversal and documented stack use;
- explicit capacity errors and build-time/resource diagnostics;
- no assumption that `Task`, `MainActor`, desktop timers, Objective-C, or a
  font/resource loader exists.

The distinct module targets may link into one firmware image and generic
specialization may erase abstraction overhead. Link-time flattening does not
permit dependency inversion or source-level ownership leaks.

Large fixed-capacity storage should support caller-owned long-lived
workspaces. The legacy stack-ownership proposal shows that embedding multiple
large inline arenas in a call frame can exceed nRF52840 stack limits even when
total RAM appears acceptable. Exact workspace APIs and frame budgets require a
separate approved contract; this RFC establishes only that layer boundaries
must not force copies or stack ownership of large fixed stores.

## Performance

The architecture adds lowering boundaries, but they should be statically
specializable and streamable. The expected MVP hot path is view expansion,
layout, operation emission, text/line rasterization, damage selection, and
display transfer.

Performance validation should report, per supported configuration:

- invalidation-to-frame latency;
- layout and render-operation counts for the fixed Signal Analyzer hierarchy;
- operations, pixels, and bytes processed per presented frame;
- full-redraw and selected partial-update frame time where both exist;
- display-transfer time separately from GiftUI CPU work;
- sustained ingestion at 80 transitions per second while presenting every
  250 milliseconds;
- worst-case stack high-water and any heap/allocation count required by the
  selected profile.

The nRF52840 path should use bounded tiles or retained display writes rather
than require a full 480 x 320 RGB565 framebuffer, which would consume 307,200
bytes before runtime, state, stack, and firmware needs. Existing evidence uses
a maximum 480 x 4 x 2-byte tile, or 3,840 bytes; retaining that bound is a
candidate subject to measurement against the final Signal Analyzer geometry.

No universal frame-time budget is approved here. The Signal Analyzer's
250-millisecond presentation interval supplies the required end-to-end
deadline; downstream Specifications should allocate component budgets after
measurement on each target.

## Memory / Binary Size

Static conformance requires resource accounting by ownership boundary:

- graph/layout nodes and traversal depth;
- state slots and value storage;
- hit regions and event/action queues;
- render-operation buffering, if any;
- raster tile or surface storage;
- text/font resources;
- driver and transport buffers;
- stack frames, total stack high-water, linked RAM, and flash;
- generic-specialization and modifier-chain code size.

The streaming render boundary avoids making an array-backed `DisplayList` a
universal RAM cost. Optional facilities such as a generic constraint solver,
retained render tree, alpha compositor, image decoder, runtime font loading, and
unused drivers should remain outside the linked static configuration rather
than merely disabled by runtime flags.

The module graph may increase module metadata, generic specialization, build
graph, and cross-module optimization costs. Keeping the targets in one SwiftPM
distribution package avoids a manifest per layer while retaining compiler-
checked imports. Release and embedded builds must measure the remaining costs
and enable whole-module and link-time optimization where supported. A measured
cost may justify refining a boundary through a new RFC/ADR; it does not
authorize silently moving responsibilities across an ownership boundary.

## Alternatives

### Alternative A — Backends consume the semantic view/runtime graph

Each backend could inspect GiftUI nodes such as stacks, text, and buttons and
choose native or raster equivalents. This can reduce one lowering step and may
help a native-widget backend exploit platform controls.

It also couples every backend to identity, state, layout, modifiers, and
semantic evolution. Backends would duplicate semantic interpretation, static
and growable graph representations would leak across the SPI, and cross-backend
conformance would become much harder. This alternative is preferable only if
GiftUI intentionally delegates semantic ownership to another retained UI
framework, which is not the current MVP goal.

### Alternative B — Retained render tree followed by a display list

GiftUI could always build a backend-neutral retained render tree, diff it, and
then lower changes into a display list. This offers a natural place for render
identity, damage propagation, retained resources, and capable desktop
backends.

It introduces two intermediate representations, storage for both, identity
and diffing rules, more copies or borrows, and two bounded-capacity problems on
the static path. It becomes preferable if measurements demonstrate that
partial reconciliation or a required backend cannot be implemented cleanly
over streamed normalized operations. The proposed MVP starts with one
operation vocabulary and leaves retained rendering as an extension.

### Alternative C — Direct semantic traversal into each concrete backend

The runtime could skip a named render representation and invoke backend
methods while traversing laid-out semantic nodes. This minimizes retained
storage and resembles the current static sink path.

Without a normalized operation contract, however, semantic cases tend to
become backend methods and the boundary drifts toward Alternative A. A typed
ordered render sink preserves direct emission while making the intermediate
vocabulary explicit and independently testable.

### Alternative D — Separate target architectures

GiftUI could expose `GiftUI` and `GiftUIStatic` as distinct frameworks with
different view, layout, rendering, and backend models. Each could optimize for
its environment with fewer portability constraints.

This would weaken the MVP's central portability claim, duplicate semantic and
test contracts, and invite behavioral drift. It is preferable only if shared
portable semantics prove impossible for the Signal Analyzer after measured
experiments. The proposed design instead varies storage and composition
vertically beneath one portable API.

### Alternative E — Platform-owned vertical stacks

Large Linux, Qt, or embedded platform modules could own runtime, layout,
rendering, input, display, and hardware integration end to end. This simplifies
initial composition and may mirror deployment packaging.

It also duplicates reusable raster, display, input, and semantic behavior and
makes platform names accidental architecture. The proposed design permits
platform presets but keeps ownership in the narrowest reusable layer.

### Alternative F — General constraint solver as the core layout model

A universal solver could express advanced cross-view relationships and make
some layouts concise. It carries algorithmic, memory, code-size, and bounded
storage costs not justified by the fixed Signal Analyzer hierarchy and does
not naturally match the proposed-size model familiar from SwiftUI.

An optional constraints package could be added later if a concrete feature
requires it. The MVP uses proposal-based layout.

### Alternative G — One package with one undifferentiated target

GiftUI could distribute one product backed by one target containing portable
declarations, runtimes, layout, rendering, backends, platforms, and device
integrations. This would minimize manifest structure and explicit target
dependencies.

It would also erase compiler-enforced import boundaries inside the package,
permit platform or backend dependencies to leak into portable code, and make
the proposed ownership graph difficult to test. It is preferable only if the
MVP abandons those ownership boundaries, which would contradict this RFC's
core direction.

### Alternative H — Multiple independently distributed Swift packages

GiftUI could place logical families in separate Swift packages, each with its
own manifest, products, targets, dependency graph, and potentially independent
release lifecycle. This can strengthen distribution isolation, permit
independent versioning, or accommodate different toolchain and dependency
requirements.

For MVP it adds manifest, dependency-resolution, release, integration, and
cross-package testing overhead without an accepted distribution requirement.
It becomes preferable when an independently consumed component, incompatible
toolchain boundary, dependency cycle, release/versioning requirement, or
measured build problem cannot be handled cleanly by multiple targets in the
single package. FW-016 preserves that reassessment.

## Rejected Approaches

For the proposed MVP direction, Alternatives A and C are rejected because
backends must consume the ordered render-operation IR rather than semantic
views. Alternative B is rejected as an MVP requirement because a retained
tree adds a second representation and bounded-storage problem; it remains
preserved as FW-004. Alternative D is rejected because the targets share one portable semantic model. Alternative E is rejected because
platform modules are compositions rather than semantic owners. Alternative F
is rejected because the Signal Analyzer does not justify a general solver.

Alternative G is rejected because one undifferentiated target/module would
erase the compiler-enforced import boundaries required by the maintained MVP
architecture. Alternative H is not selected for MVP: GiftUI is distributed as
one Swift package whose multiple targets/modules enforce the dependency graph.
Multiple packages are not rejected permanently; FW-016 preserves the
post-MVP decision and its evidence triggers.

## Compatibility

### Source compatibility

Portable view syntax should remain familiar and existing conforming
proof-of-concept views should migrate with limited changes. APIs that expose
heap-dependent representations, backend types, or target mechanics may move or
become unavailable to portable builds. Each downstream Specification should
include source migration examples.

### Behavioral compatibility

Shared semantic suites must preserve observable portable behavior across
target integrations: layout, state lifetime, invalidation, render-operation
order, input routing, and capacity failure semantics. Pixel output may differ
by quantization, font rasterization, rotation, or physical format while still
conforming to one render contract.

### Package and module compatibility

Existing product names other than `GiftUI` are not architectural authority.
Migration will split, move, adapt, or replace current code so the target/module
graph enforces the approved partial order. The MVP uses one SwiftPM
distribution package with multiple targets and the products needed to expose
approved client, host, and integration modules. Portable application code
continues to depend only on and import `GiftUI`.

### ABI and data compatibility

The MVP does not promise ABI stability or persistent UI data formats. Render
operations should initially be versioned through source contracts and
conformance tests rather than serialized interchange formats.

## Testing Strategy

### Semantic runtime conformance

Run the same fixed Signal Analyzer and smaller fixtures across
the three Static integrations. Compare structural identity behavior, state lifetime,
invalidation/coalescing, layout bounds, hit regions, action results, ordered
render operations, and deterministic overflow behavior.

### Layout contracts

Test proposal, intrinsic measurement, min/max/fixed/infinite frame behavior,
spacing, alignment, padding, stacks, overlays, spacers, coordinate arithmetic,
and capacity limits independently of a pixel backend.

### Render-boundary contracts

Replay golden normalized operation sequences through recording,
framebuffer/RGBA, RGB565 tile, and embedded display paths. Check clipping,
quantization, text metrics, line strokes, operation ordering, surface bounds,
and failure propagation.

### Backend, platform, and driver contracts

Test each backend against the render SPI, each platform adapter against its OS
event/presentation contract, and each driver against controller/transport
fixtures. Do not repeat all semantic tests for every driver.

### Supported-configuration integration

Validate the Signal Analyzer in progression:

1. macOS Static for semantic and pixel triage, bounded composition and source invariance;
2. Raspberry Pi 1/Linux Static with framebuffer, PiScreen, and real input;
3. nRF52840 Static with TFT and connected input/display hardware.

Hardware-free builds, host tests, simulators, and ELF/resource checks do not
substitute for connected-board evidence. Raspberry Pi validation must confirm
`armv6l`; nRF52840 firmware must retain the required hard-float ELF attributes.

Implementation and conformance work must collect bounded aggregate evidence
for B3-B16 on the nRF52840 configuration, including identity and queue
representation, workspace ownership, stack high-water, and linked RAM/flash.
Specifications set exact widths and capacity values. This evidence is not an
RFC approval blocker; if it demonstrates that the proposed ownership,
lifetime, or dependency boundaries are infeasible, affected implementation
must stop and return the conflict to RFC/ADR review rather than weakening the
boundary in a Specification or in code.

### Dependency enforcement

Add target-graph and import-boundary tests that fail on an upward import, on a
target grouping that makes a prohibited import possible, and when portable
layers import concrete backends, platforms, drivers, OS/RTOS modules, or HALs.
The tests must also prove that `GiftUITextResources` imports only `GiftUI`,
that both `GiftUILayout` and `GiftUIRenderCore` import the shared contract
module rather than each other for text identity, and that concrete font
packages are imported only by composition, tooling, or raster-provider
targets. No second font-resource, font-instance, or glyph identity type may
bridge the boundary.
Static builds should also prove that omitted optional facilities are not
linked.

## Risks

- **The render vocabulary becomes a lowest-common-denominator API.** Keep it
  semantic enough to express required output and validate it against both
  framebuffer and embedded display paths before approval.
- **Module boundaries increase build or binary cost.** Measure incremental
  builds, release code size, metadata, and cross-module specialization; use
  one distribution package and link-time optimization without reversing the
  target import graph.
- **Target behavior diverges.** Use shared semantic fixtures and
  compare resolved layout and render operations before backend-specific work.
- **The separate capability RFC conflicts with these boundaries.** Treat
  RFC-002's dependency direction and non-inversion rules as constraints on
  RFC-006. Reconcile RFC-006 before it advances if its proposed integration
  violates them; do not embed capability semantics in RFC-002.
- **Platform presets regain ownership.** Enforce downward imports and keep
  presets as composition roots with no new portable semantics.
- **Large inline static values move cost onto the stack.** Support
  caller-owned workspaces, inspect critical frames, and require stack
  high-water evidence on connected hardware.
- **A painter or native backend does not fit ordered operations.** Revisit
  FW-004 when a concrete backend or measurement meets its trigger; the MVP
  does not add a retained layer speculatively.
- **Whole-root MVP rendering hardens into a permanent limitation.** Keep
  identity and invalidation ownership above rendering so later partial
  reconciliation does not change backend semantics.

## RFC Decomposition Assessment

The matrix has been reviewed using the repository's independently reviewable
decision-cluster criteria. It does not justify another RFC merely for a layer
or interface:

| Matrix scope | Governing artifact | Why no additional RFC is needed |
| --- | --- | --- |
| B1-B3, B5, and B7-B10 | RFC-002 | Declarative-to-layout lowering, normalized rendering, backend/display separation, and sibling input admission are the core dependency-direction decision. Splitting them would make each focused artifact depend on the others to remain coherent. |
| B4 | RFC-003 | Text geometry, exact resource identity, and the dedicated `GiftUITextResources` physical contract owner have independent alternatives and evidence, so the existing focused RFC remains justified; RFC-002 mirrors its selected dependency arrows in the integrating DAG. |
| B6 and B16 | RFC-004 | Cycle ordering, synchronous handoff, frame lifetime, logical commit, and lower presentation/input coherence form one independent execution decision cluster. |
| B15 and the failure aspects of all rows | RFC-005 | Explicit outcomes, policy ownership, and diagnostic independence are independently reviewable across every layer. |
| B12-B13 | RFC-006 under PROPOSAL-004 | Capability physical ownership, vocabulary, inputs, results, resolution, propagation, consumption, policy, and absence behavior have a separate accepted problem, alternatives, and evolution path. RFC-002 retains only dependency-direction and non-inversion constraints. |
| B14 | Consumer RFC or Specification; RFC-007/FW-009 preserve generalization | No common Service foundation is justified until multiple approved consumers demonstrate shared semantics or a dependency problem. |
| B11 public observable state | [PROPOSAL-005](../proposals/proposal-005-observable-reference-state.md), beginning the separate feature lifecycle required by MVP Scope | RFC-002 fixes runtime ownership and the publication seam but cannot select the public state architecture. |
| Canvas public drawing semantics used by B5 | Accepted [PROPOSAL-006](../proposals/proposal-006-canvas-path-stroke-drawing.md), approved [RFC-009](rfc-009-canvas-path-stroke-drawing-architecture.md), and accepted [ADR-028](../adrs/adr-028-post-layout-canvas-derivation-and-cycle-local-plan.md) through [ADR-031](../adrs/adr-031-bounded-canvas-failure-and-startup-gate-integration.md) | RFC-002 fixes the render-layer placement of resolved drawing intent; the accepted Canvas decisions establish its architecture, while an approved drawing Specification must still define the exact public contract. |

Declarative composition, layout, the non-text render vocabulary, backend SPI,
display/driver separation, and pointer/touch admission now have sufficient
architectural ownership here for later Specifications to define exact APIs,
types, capacities, algorithms, and conformance cases without selecting a new
architecture. If review later exposes a credible alternative that can be
approved independently, the decomposition may be revisited; document length
or module count alone is not such evidence.

## Open Questions

RFC-002 has no remaining open question about whether to create another layer
RFC. The following list records the coordinated status; both items are
resolved in the coordinated RFCs:

1. **Operation ownership and the logical commit boundary are resolved in the
   coordinated RFCs:** RFC-004 now requires every
   first-party MVP backend to consume the ordered operation stream once during
   synchronous frame offer without retaining or replaying it. Complete accepted
   handoff commits the logical frame and routing. Refusal is permitted only
   before irreversible output; retryable refusal retains constant-space intent
   for the latest published revision and requests finite, separately paced
   rederivation without replaying client effects or the refused payload. Later
   presentation and device health remain in the target integration, which
   coordinates them with physical input. Presentation-coupled events carry
   eligible physical-presentation provenance, are validated again at runtime
   admission, and fail closed by dropping and cancelling their pointer
   sequence rather than being deferred or retargeted. Replayable operation
   storage and generalized post-handoff recovery are outside MVP scope and
   preserved by
   [FW-010](../future-work/fw-010-backend-transport-submission-retry.md).
2. **Failure placement is resolved in the coordinated RFCs:** RFC-005 places
   dependency-free failure facts in `GiftUIFailureCore` and execution
   correlation in `GiftUIFailureExecution`, which depends only on the core and
   RFC-004's execution contract. Capability-system placement and mechanisms are
   not resolved by RFC-002; RFC-006 owns them subject only to B12-B13's
   dependency-direction and non-inversion constraints. This separation
   preserves B12-B16 without making RFC-002 a source of capability authority.

RFC-003 reports no remaining architectural open questions. Its licensed
reference-resource and bounded static text evidence remain downstream
Specification prerequisites rather than RFC-002 blockers. Observable state
and Canvas now have accepted Proposals, approved RFCs, and accepted ADRs. Their
architectures are established outside RFC-002; approved downstream
Specifications remain required before implementation of their public
contracts.

## Deferred and Follow-up Work

- [FW-069](../future-work/fw-069-capability-inspection.md) defers public capability inspection
  until a consuming tool needs to compare or reproduce effective results.

- [FW-063](../future-work/fw-063-additional-runtime-profile.md) preserves the
  second-profile question. Revisit when a concrete product cannot meet its
  needs with Static and the cost of another realization can be evaluated.

- [FW-004](../future-work/fw-004-retained-render-tree.md) preserves exploration
  of a retained render tree. MVP uses only the ordered render-operation IR;
  the IR must allow a future retained producer without changing frontend or
  layout contracts.
- [FW-005](../future-work/fw-005-alternative-geometry-scalars.md) preserves
  possible fractional, fixed-point, or floating-point geometry work. MVP uses
  checked integers.
- [RFC-003](rfc-003-deterministic-text-rendering-architecture.md) owns text
  geometry, font resources, positioned glyph operations, and glyph
  rasterization. RFC-002 retains only the rule that GiftUI owns text geometry
  above target rasterization.
- [RFC-004](rfc-004-run-cycle-and-frame-transaction.md) owns run-cycle, commit,
  frame, and presentation-transaction semantics.
- [RFC-005](rfc-005-failure-diagnostics-propagation.md) owns error and
  diagnostic propagation across the layers.
- [RFC-006](rfc-006-capability-system-architecture.md) owns the capability
  physical ownership, vocabulary, contribution and resolution mechanisms,
  propagation, consumption, policy relationship, diagnostics, absence
  behavior, and MVP catalogue. RFC-002 supplies only the dependency-direction
  and non-inversion constraints that its integration must preserve.
- [RFC-007](rfc-007-delegated-services-architecture.md) preserves the paused
  shared delegated-Service design. Current consumer-specific environmental
  contracts remain with RFC-004, RFC-005, or later approved feature work.
- [PROPOSAL-005](../proposals/proposal-005-observable-reference-state.md)
  begins the separately governed observable reference-state lifecycle. It is
  a draft and does not yet authorize RFC or downstream contract work.
- [PROPOSAL-006](../proposals/proposal-006-canvas-path-stroke-drawing.md)
  is the accepted basis for the separately governed Canvas/path/stroke
  lifecycle. Approved [RFC-009](rfc-009-canvas-path-stroke-drawing-architecture.md)
  and accepted [ADR-028](../adrs/adr-028-post-layout-canvas-derivation-and-cycle-local-plan.md)
  through [ADR-031](../adrs/adr-031-bounded-canvas-failure-and-startup-gate-integration.md)
  establish the architecture; an approved drawing Specification remains the
  next gate.
- [FW-009](../future-work/fw-009-shared-delegated-service-foundation.md)
  records the concrete triggers for reconsidering a shared Service package and
  catalogue without adding it to MVP scope.
- [FW-010](../future-work/fw-010-backend-transport-submission-retry.md)
  preserves replayable operation or backend-derived payload storage and post-
  handoff recovery policy as post-MVP work. Revisit only when a supported
  backend demonstrates a measured downstream availability or presentation/
  input-coherence requirement that bounded local handling cannot satisfy.
- [FW-016](../future-work/fw-016-post-mvp-package-distribution-topology.md)
  preserves reconsideration of the one-package MVP distribution. Revisit when
  independent consumption or versioning, incompatible toolchains, dependency
  constraints, or measured build and release costs demonstrate that several
  packages or another topology would be preferable.
- [FW-017](../future-work/fw-017-public-binding-abstraction.md) preserves a
  public two-way `Binding` abstraction and binding-dependent controls as
  post-MVP work. The MVP exposes only the state and action behavior required by
  the Signal Analyzer and does not establish binding ownership or lifetime.
- Existing proof-of-concept code will be revised and fitted into the accepted
  module graph through later ADRs, Specifications, and migration planning. It
  is not an input to the target architecture.

## Decision Summary

The RFC-013 companion amendment above adds a candidate decision for later
extraction/amendment; existing ADRs are unchanged. Its open review points remain
explicit above and in RFC-013, independently of the retained baseline below.

This approved RFC requires the following architecturally significant choices
to be extracted into separate ADRs:

1. GiftUI owns semantic UI and proposal-based layout above a backend-neutral
   render boundary; backends do not consume the view/runtime graph.
2. The Static runtime supports target-specific bounded storage beneath
   one portable declarative semantic model.
3. The MVP render boundary uses one normalized ordered operation vocabulary
   consumed once through synchronous streaming; no backend retains or replays
   the operation stream, and no retained render tree or replay storage is
   required. The boundary permits a future retained producer without changing
   frontend or layout contracts.
4. Backends, display/input drivers, and transport/HAL integrations have
   separate ownership with strictly downward dependencies.
5. Supported platforms are target-host compositions or presets, not owners of
   cross-cutting GiftUI semantics.
6. Logical ownership is enforced by the acyclic target/module import graph and
   dependency tests. The MVP is distributed as one Swift package containing
   multiple targets and products; `GiftUI` remains the portable declaration
   module and product rather than an upward-importing umbrella facade.
7. The active MVP profile and component graph are immutable after stack
   assembly; runtime presence and failure are operational state.
8. The core layout and Canvas geometry use checked integer scalars; a general
   constraint solver is an
   optional future facility rather than an MVP dependency.
9. Existing proof-of-concept code conforms to or migrates toward the new
   boundaries and does not determine them.
10. Backend-neutral input normalization is a sibling integration seam feeding
    runtime admission, not part of the render backend SPI; runtime-owned hit
    maps remain parallel to render payloads. Presentation-coupled events carry
    provenance, stale events are dropped without retargeting, and Core owns
    bounded pointer sequencing plus current-revision hit, identity, and
    disabled-state validation.

Text ownership, run-cycle semantics, error propagation, and the capability
system remain governed by their focused lifecycle artifacts rather than ADRs
extracted from this RFC. RFC-003's selected `GiftUITextResources` contract
owner is reflected in this RFC's integrating module graph but remains part of
the text decision cluster. A shared delegated-Service foundation is not an
active MVP decision and remains deferred through RFC-007 and FW-009.

## References

- [PROPOSAL-003: GiftUI MVP Architecture Establishment](../proposals/proposal-003-giftui-mvp-architecture-establishment.md)
- [PROPOSAL-005: Observable Reference State](../proposals/proposal-005-observable-reference-state.md)
- [PROPOSAL-006: Canvas, Path, and Stroke Drawing](../proposals/proposal-006-canvas-path-stroke-drawing.md)
- [PROPOSAL-001: GiftUI MVP Baseline Charter](../proposals/proposal-001-giftui-mvp-baseline-charter.md)
- [PROPOSAL-004: GiftUI Capability System](../proposals/proposal-004-capability-system.md)
- [RFC-001: Signal Analyzer Application Architecture](rfc-001-signal-analyzer-application-architecture.md)
- [RFC-003: Deterministic Text Rendering Architecture](rfc-003-deterministic-text-rendering-architecture.md)
- [RFC-004: Run Cycle and Frame Transaction Architecture](rfc-004-run-cycle-and-frame-transaction.md)
- [RFC-005: Failure and Diagnostics Propagation Architecture](rfc-005-failure-diagnostics-propagation.md)
- [RFC-006: GiftUI Capability System Architecture](rfc-006-capability-system-architecture.md)
- [RFC-007: GiftUI Delegated Services Architecture](rfc-007-delegated-services-architecture.md)
- [FW-004: Retained Render Tree](../future-work/fw-004-retained-render-tree.md)
- [FW-005: Alternative Geometry Scalar Representations](../future-work/fw-005-alternative-geometry-scalars.md)
- [FW-016: Post-MVP Package and Distribution Topology](../future-work/fw-016-post-mvp-package-distribution-topology.md)
- [FW-017: Public Binding Abstraction](../future-work/fw-017-public-binding-abstraction.md)
- [GiftUI MVP Scope](../iterations/iteration-001-mvp.md)
- [GiftUI Vision](../VISION.md)
- [GiftUI Principles](../PRINCIPLES.md)
- [GiftUI Framework Proof-of-Concept Specification](../engineering/POC_HISTORICAL_BASELINE.md)
- [GiftUI Runtime Profile Migration Plan](../engineering/POC_HISTORICAL_BASELINE.md)
- [GiftUI Embedded Layer Inventory](../engineering/POC_HISTORICAL_BASELINE.md)
- [GiftUI Raspberry Pi Platform](../engineering/POC_HISTORICAL_BASELINE.md)
- [GiftUI nRF52840-DK Platform Specification](../engineering/POC_HISTORICAL_BASELINE.md)
- [GiftUI KMRTM24024 Stack Ownership Proposal](../engineering/POC_HISTORICAL_BASELINE.md)
- Maintainer-provided architecture layers and boundaries attached to the RFC
  authoring request on 2026-08-14.
