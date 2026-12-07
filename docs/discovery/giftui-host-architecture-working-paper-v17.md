# GiftUI — Composable Host Infrastructure

**Document type:** Architecture working paper / RFC preparation  
**Status:** Draft for discussion; not an accepted architectural decision  
**Scope:** Existing host and backend foundation, proposed generalization, integration and support model  
**Source baseline:** `level-two/GiftUI`, branch `iteration-003-bounded-preparation`, commit `fca67ce0f8b39ff5f485755bd975dec33d1d773d`
**Supplementary input review baseline:** `main`, tree `05910a57d80783edddda6db805894a61de58697f` (2026-11-26; §19)

## 1. Purpose

This document consolidates knowledge about the existing GiftUI host, rendering and platform integration architecture and proposes a direction for its generalization. It is input to a future RFC, not a replacement for approved specifications, an implementation plan or a commitment to a particular API or package structure.

The objective is to enable independently developed components to be assembled into compatible, resource-bounded UI stacks that can be integrated into different execution environments without changing portable application presentation or requiring modifications to GiftUI Core for each new device.

### Architectural direction for the next design cycle

Section 25 develops the Frontend, Backend and Host boundary and allocates graphics composition decisions to a proposed Backend RFC. §§25.4–25.10 incorporate the supplementary Backend AS-IS review, responsibility matrix, consumer surfaces, gap routing and parallel-workstream coordination.

Section 25.1 applies the input review in §19 to this boundary and identifies the presentation evidence an external pointer source needs.

The preferred direction emerging from the three sensitivity reviews is a **Host as coordinator of a compatible UI stack**, not a controller of a prescribed pixel-production pipeline. The Host coordinates stable semantic obligations across subsystems; the subsystems own their realization and may themselves be composed from specialized components. This is the working direction selected for further design, not an accepted ADR or a change to established specifications. Sections 4.7 and 15.7 consolidate the rationale, alternatives and evidence needed to turn this direction into reviewable decisions. Section 17 tests the direction against the audited foundation, near-term targets, migration risks and role coverage. Section 18 extends that assessment to client adoption scenarios, containing environments and UI-session boundaries. Section 19 reviews the input subsystem, its existing contracts, platform integration and future design pressures. Section 20 evaluates future Simulator Developer design pressures without expanding the supported role or delivery scope. Section 21 extends that review to external development, simulation and testing infrastructure, including IDE-independent execution and automation boundaries. Section 22 evaluates Swift Package Traits as a candidate mechanism for optional build-time observability. Section 23 reviews application and graphics resource integration solely for Host architectural sensitivity; the general resource subsystem remains Future Work. Section 24 extends the review to runtime and platform resource provisioning, allocation, ownership and lifecycle; generalized resource management remains Future Work. 

The objective is controlled composability: expand the set of viable implementations while reducing what the common Host must know. Do not equate architectural extensibility with universal interchangeability, arbitrary runtime assembly or an obligation to support every combination.

Three reference hosts constrain the initial design:

- **macOS native application Host** — native desktop development and application integration.
- **Linux display Host on Raspberry Pi** — Linux display integration, with Raspberry Pi as the reference environment.
- **Zephyr-based generic embedded Host, validated on nRF52840** — integration into an existing RTOS application, without coupling the generic Host to a board or display controller.

These hosts are vehicles for validating the architectural model, rather than an exhaustive platform support list.

### 1.1 Reading conventions

- **Established:** a contract documented in the source baseline. This does not imply that every implementation has been inspected.
- **Proposed:** an architectural direction to evaluate in the RFC.
- **Open:** a decision or evidence gap requiring investigation.
- **Reference:** a bounded configuration or workload used for verification, not a general architectural requirement.

### 1.2 Source status and limitations

The specifications README identifies SPEC-003/004/005/008/009/014 as implemented. SPEC-001/002/006/007/010/011/012/013/015 are approved with coordinated RFC-014 amendments; their previous implemented baseline is preserved at `53740a73`. Prior evidence does not establish conformance to amended contracts. Individual amendments and exceptions must be read in their respective documents.

Except for the supplementary input review (§19) and specification-level resource review (§23), this paper is based on the specification review performed at the original source baseline, not a fresh source-code audit. The input review uses a later `main` tree and selective source inspection; it does not update the status or conformance claims for the rest of the paper. It does not establish actual algorithm sharing, platform performance, hardware conformance or the implementation status of every amended requirement. Proposed names and classifications are conceptual unless explicitly identified as existing contract names. Section 21 consolidates discussion-derived external ecosystem observations and architectural hypotheses; it is not a fresh documentation or repository audit. Section 24 begins with a discussion-derived sensitivity review and adds a selective specification and external-documentation follow-up (§§24.11–24.18); no fresh implementation audit or hardware experiment is claimed.

The supplementary Backend AS-IS review (§§25.4–25.10) uses the branch `iteration-004-host` as reviewed on 2026-11-29. No immutable commit pin or implementation audit is established for that review; it does not change the original baseline or its status claims.

## 2. Design goals and principles

1. **Reuse first:** retain existing focused contract owners and common algorithms where suitable; generalize only where current boundaries prevent the intended integrations.
2. **Composition over vertical specialization:** a new board, display or transport should not normally require a new runtime or a complete platform-specific stack.
3. **Bounded extensibility:** third parties can implement supported integration contracts without extending GiftUI's own support commitments to every possible combination.
4. **Explicit compatibility:** conformance of individual components does not imply compatibility of their composition. Validate structural, semantic, resource and lifetime constraints.
5. **Explicit ownership:** distinguish owned resources, borrowed resources and externally managed access. Preserve resource lifetime through completion or cancellation of outstanding work.
6. **Portable semantics:** no target-specific behavior in portable views, semantic expansion, layout or render lowering.
7. **Static-profile integrity:** no mandatory heap allocation, runtime discovery, unbounded collections or escaping closures in the embedded composition path.
8. **Testability by construction:** controllable time, input, scheduling, presentation and completion are first-class integration seams.
9. **Evidence and accountability:** distinguish declared compatibility, verified configurations, resource measurements and support ownership.
10. **No unnecessary abstraction:** do not turn GiftUI into a general HAL, device registry, package manager or universal simulator.

11. **Reference implementations do not define architectural limits:** distinguish established contract restrictions, reference selections and genuinely general Host invariants.
12. **Presentation independence:** coordinate presentation through its semantic boundary, without imposing a particular encoding, storage layout, raster realization, transfer or physical update strategy.
13. **Independent progress:** distinguish admitted application facts, UI derivation, presentation acceptance, resource release and device progress; presentation pacing must not silently discard admitted facts.
14. **Resource suitability and scoped guarantees:** capacity alone is insufficient; properties, placement, access, ownership and lifetime matter. State the scope and phase of each guarantee.
15. **Build and execution independence:** do not unnecessarily bind integration contracts to a processor, OS, scheduler, compiler invocation or firmware build system.
16. **Layered observability:** evidence at one semantic, rendering, resource or device boundary does not establish correctness at another.

17. **Integration into existing products:** a Host need not own the product composition root, startup, execution environment or final executable.
18. **Reuse at existing integration boundaries:** reuse initialized components, hardware abstractions and services where their semantics satisfy the applicable contracts.
19. **Independent lifecycle authority:** resource ownership, initialization authority, execution authority and presentation authority are distinct; exercise only granted authority.
20. **Independence of reusable infrastructure:** avoid unnecessary frontend or runtime-specific dependencies in presentation and integration infrastructure; alternative producers must satisfy applicable contracts.
21. **Explicit replacement boundaries:** distinguish retained, adapted and replaced responsibilities and the compatibility properties actually established.
22. **Migration-aware observability:** identify original, integrated and resulting product configurations, adaptation overhead and observation boundaries.

23. **Rendering realization independence:** common Host infrastructure should depend on semantic endpoint obligations, not require a particular raster surface, pixel buffer, command representation or execution engine.
24. **Independent resource consumption:** safe reuse depends on retirement of all relevant consumers, not merely completion of an individual frame transaction.
25. **Semantic equivalence across execution strategies:** acceleration and fallback must preserve applicable rendering semantics and resource constraints; availability of an implementation alone is not conformance.
26. **Independent device progress:** device servicing, presentation progress and power-management obligations may exist independently of UI derivation and application activity; their owners and progress conditions must be explicit.
27. **Minimal conforming composition:** architectural responsibilities do not imply mandatory runtime machinery; a constrained integration should satisfy applicable obligations without unnecessary components, storage or execution infrastructure.
28. **Architecture validation without support expansion:** diverse experimental configurations may challenge extension boundaries without becoming supported reference configurations; experimental evidence and support commitments remain distinct.

29. **Semantic coordination:** coordinate explicit obligations at subsystem boundaries rather than prescribe internal execution stages.
30. **Hierarchical composition:** expose whole compatible subsystems at the common boundary; expose narrower replacement points inside a realization family only where justified.
31. **Bounded variability:** declare admissible compositions and supported overrides; do not promise arbitrary component interchangeability.
32. **Local complexity:** keep realization-specific ordering, memory, synchronization and recovery in the subsystem that owns them; expose the obligations relevant to its consumers.
33. **Strong contracts:** permit implementation variation without silently weakening application meaning, lifetime, failure, execution or resource guarantees.

These additions are proposed design guardrails. They neither amend established specifications nor require implementation of alternative backend strategies in the initial delivery.

## 3. Existing foundation (AS-IS)

### 3.1 Contract ownership inventory

| Existing module | Established responsibility | Source |
| --- | --- | --- |
| `GiftUI` | Portable values, geometry, normalized input vocabulary, client declarations and logical color | SPEC-002, 008 |
| `GiftUIRenderCore` | Normalized operation meaning, headers, ordered sink transport, recording sink and bounded production error value | SPEC-008, 012 |
| `GiftUIRenderLowering` | Style resolution, correlation of semantic/layout results, preflight, validation, production and workspace rules | SPEC-008 |
| `GiftUIInteraction` | Portable hit routing, bound action records and gesture resolution; runtime coordinator owns action/model binding and dispatch | SPEC-011 (supplementary review §19) |
| `GiftUIExecution` | Execution identities, phases, admission and wake seams, frame envelope and synchronous one-shot offer | SPEC-009 |
| `GiftUITextResources` | Exact resource identities, metrics and compatible raster views; no concrete assets or registry | SPEC-005 |
| `GiftUISurfaceCore` | Surface descriptor, encoded pixel value, writable surface contract and recording fixtures | SPEC-014 |
| `GiftUIRasterCore` | Raster payload limits, canonical encoding functions, raster sink contract and golden fixtures | SPEC-014 |
| `GiftUIDisplayCore` | Display reservation, payload writer, target protocols, transfer outcomes and target-local health facts | SPEC-014 |
| `GiftUIBackendIntegration` | Joins raster realization, surface, exact text resources and display target into a synchronous endpoint | SPEC-014 |
| `GiftUICapabilities` | Typed requirements, contributions, policy, pure resolution, effective results and snapshot | SPEC-004 |
| `GiftUIFailureCore` | Portable failure facts, outcomes and containment vocabulary | SPEC-003 |
| `GiftUIFailureExecution` | Correlation and mapping of failure facts to execution identities | SPEC-003, 009 |
| `GiftUIRuntimeCore` | Common coordinator sequencing, structural validation and storage audit | SPEC-013 |
| `GiftUIRuntimeDynamic` / `GiftUIRuntimeStatic` | Profile-specific concrete storage; common algorithms are not duplicated | SPEC-013 |
| `GiftUIHostConfiguration` | Pure validation, assembly reports, owner adapters and reference-host composition support | SPEC-015 |

The supplementary resource review (§23.1) expands the SPEC-005 ownership and integration case without changing this inventory or its baseline. These are existing contract owners, not a proposal to rename or merge targets. The approved import graph remains authoritative. In particular, backends do not import semantic/layout/lowering or concrete runtime profiles; capability resolution does not import concrete components; low-level producers do not manufacture execution correlation; diagnostics do not own correctness or health.

### 3.2 Render stream and execution boundary

The runtime coordinates semantic expansion, layout and shared lowering. The output boundary is the normalized ordered render stream, not a retained view tree or a device-specific display list.

Relevant existing types include `RenderPlanHeader`, `RenderOperationSink`, `DrawingOperationSink`, `RenderSinkCapacity`, `FillRectOperation`, `PositionedGlyph`, `PositionedGlyphOperationHeader`, `StraightLineStrokeHeader`, `StraightLineStrokeView`, `RenderProductionError`, `SynchronousFrameEndpoint`, `FrameProvenance`, `FrameStreamResult` and `FrameOfferResult`.

The backend consumes opaque rectangles, positioned glyphs and straight-line strokes in painter order. It must preserve clipping, damage, geometry and exact text identity. Borrowed operations and resource views cannot survive their call. The producer body is invoked at most once for an offer. Replay, retaining borrowed command streams and backend-side semantic/layout reinterpretation are not allowed.

The runtime retains semantic and publication authority; the backend owns presentation responsibility at the handoff boundary. Refusal and recovery do not replay an admitted application fact or action, old Canvas closure, plan or stream. A later derivation produces new data according to SPEC-009.

### 3.3 Surface and pixel infrastructure

`CanonicalEncodedPixel` represents the selected encoding, byte count and up to four bytes. `RasterSurfaceDescriptor` fixes bounds, encoding, row stride, realization and region extent. `RasterSurface` exposes descriptor, writable capacity, frame begin/finish/discard, pixel replacement and presentation-responsibility state.

Canonical formats are:

| Format | Exact representation |
| --- | --- |
| RGBA8888 | R, G, B, 255 in four bytes |
| RGB565 Big Endian | Rounded 5/6/5 channels, most significant byte first |

RGB565 quantization is `(channel * maximum + 127) / 255` with checked widened arithmetic; maxima are 31, 63 and 31. The existing MVP is opaque: no alpha blending, dithering, gamma correction, premultiplication or implicit native format substitution. Padding and stride accounting follow SPEC-014. A packed submitted horizontal region is not a padded raster row.

The current surface contract includes `presentationResponsibilityAccepted`. This is an established coupling between surface and presentation transaction semantics; whether to retain or split it is an RFC question, not a decided refactor.

### 3.4 Rasterization

`RasterFrameSink` extends `DrawingOperationSink` and exposes descriptor, `RasterPayloadLimits` and sticky local failure. Required behavior includes:

- Opaque replacement for rectangle fills and painter ordering.
- Exact glyph metrics and compatible raster payloads; no backend remeasurement, shaping, fallback or repositioning.
- Canonical binary pixel-center stroke coverage, including caps, joins, subpaths, miter limit and zero-length behavior.
- Half-open clipping against surface, damage and resolved clip; Canvas bounds are not an additional clip.
- Checked geometry and arithmetic, exact pixel encoding, bounded work and no silent truncation.

The full-surface and tiled paths must agree on the final encoded pixels for the same valid stream and resource configuration. Shared golden fixtures define the observable contract. Whether both implementations already share all coverage algorithms remains unverified.

### 3.5 Display and backend integration

`DisplayTarget` owns the display reservation and physical presentation boundary. `DisplayPayloadWriter` writes target-owned staging as ordered horizontal regions, each carrying origin, pixel count and encoding. Relevant results distinguish backpressure, refusal, failure before acceptance and failure after acceptance.

The `RasterBackendEndpoint` joins the existing sink, surface, exact metrics/raster views, limits, immutable `EffectiveRasterPresentation` and authoritative display health. It does not rerun capability resolution.

The established frame flow is:

```mermaid
flowchart TD
    A[Offer candidate] --> B[Validate offer and immutable configuration]
    B --> C[Reserve display session]
    C --> D{Reserved?}
    D -->|No| E[Refuse or fail without producer invocation]
    D -->|Yes| F[Invoke producer once]
    F --> G[Validate stream header before surface mutation]
    G --> H[Consume ordered operations and derive pixels]
    H --> I[Submit zero or more bounded payloads]
    I --> J[Finish session]
    J --> K[Accepted or contract-defined pre-transfer outcome]
```

The first irreversible effect or successful submission transfers presentation responsibility. Before transfer, a failed attempt may be discarded and the reservation cancelled. After transfer, the logical frame cannot be refused: faults are represented through health, the stream is drained or safely contained according to the contract, and the endpoint returns the prescribed accepted disposition. A post-transfer invariant violation requires quiescence, not ordinary retry. Physical presentation completion is not synonymous with logical acceptance.

Each reservation ends exactly once by finish or cancellation; cancellation is legal only before transfer. Only backend/display-owned derived data can survive handoff. The display target owns its current health; neither capability resolution nor diagnostics reconstructs it.

### 3.6 Raster realizations and resource domains

| Realization | Established behavior |
| --- | --- |
| Full surface | Consume the complete stream into bounded full-surface storage; submit one payload at finish (zero for empty damage). |
| Operation-major tiled | Visit all intersecting full-width row tiles for the current operation, submit bounded owned regions while its borrow is valid, then advance to the next operation. No tile-major stream replay. |

Tiled operation-major submission uses synchronous handoff and synchronous borrow or copy with a reusable slot. Queued handoff and ownership transfer are permitted only on the zero-or-one-payload full-surface path under the existing contract and selected capability combination. A target must reserve sufficient resources before invoking the producer; mid-frame backpressure cannot invalidate the reservation promise.

Separate accounting domains must not be conflated:

| Domain | Examples |
| --- | --- |
| Model/runtime | Model owners, registrations, staged transitions, frame pins |
| Producer | Layout, render workspace, captures, Path and sealed drawing plan |
| Raster | Full surface or bounded tile, glyph and stroke workspace |
| Payload | Encoded pixel staging and region descriptors |
| In-flight | Lower-owned storage retained through transfer completion |
| Platform | Driver headers, peripheral/control state, stack and IRQ overlap |

`RasterPayloadLimits` separately bounds raster bytes, payload bytes, regions per payload, submissions per frame, tile visits, in-flight count, glyph raster bytes and stroke workspace. Region metadata and driver storage are not hidden inside encoded-pixel capacities. Raster and payload capacities do not imply that physical storage may be aliased; ownership and lifetime evidence must establish any reuse.

### 3.7 Existing capability resolution

SPEC-004 defines four contributions: render producer, raster backend, surface/display, and host resource policy. The composition root resolves `rasterPresentation` once using the required operation set, stream lifetime, admissible encoding and realization, extents, alignment, byte limits and submission semantics. It retains the immutable effective result and passes it to the relevant consumers.

The endpoint validates exact equality of selected extent, region extent, stride, encoding, realization, lifetime and handoff and verifies local capacity. Structural workload validation (including Drawing producer capacities) is independent and conjunctive. Mutable health does not change capability contributions or trigger automatic resolution.

### 3.8 Existing Host configuration and lifecycle

SPEC-015 defines `HostComponentGraphView`, `HostComponentRecord`, `HostValidationStage`, `HostAssemblyReport`, `HostStructuralConfiguration`, `HostEndpointConfiguration`, `HostInputWakeConfiguration`, `HostPacingPolicy`, `MVPHostInstance` and `MVPHostConfigurationValidator`.

The contract includes pure bounded startup validation, activation, typed wake binding, serialized runtime opportunities, pacing, input eligibility, total residual policy and explicit ordered teardown. Validation precedes construction of live owners. Wake reasons and dirty intent may coalesce; admitted facts do not. Terminal shutdown requires a fresh host for restart rather than reactivation of retired backing.

The current graph and validator also encode Signal Analyzer application details. The 18 roles comprise runtime profile, text resources, four capability contributions, endpoint, application executor, signal source, repository, use cases, fact admission, action domain/handler, root model target, normalized input, wake requester and residual policy. Signal source/repository, the six-case action domain and analyzer workload are not universal UI-host requirements. Admission, action/model binding and application executor may represent general integration seams but need explicit classification rather than wholesale removal.

The reference pacing (250 ms frame interval) and retry limit (three retryable refusals) are not automatically universal defaults. Existing contracts remain binding for their reference configuration until revised.

For the detailed input ownership inventory, existing gate and target-specific implementation observations, see §19.1–19.3.

### 3.9 Resource accountability

Approved SPEC-013/015 amendments require a complete per-application/per-target ledger including application/source/admission/model, profile, layout/render/Canvas, text, capability, backend payload/in-flight regions, host/services/control, static initialization, stack and feasible IRQ overlap. Each allocation has an owner, count, stride/alignment, lifetime and actual linked section or stack path. Static must fit its configured RAM/flash with zero heap; Dynamic reports bounded heap and allocator overhead. No missing domain is treated as zero. Historical fixture totals and narrowly approved exceptions do not establish general budgets.

### 3.10 Current reference raster configurations

| Parameter | macOS | Raspberry Pi | nRF52840 |
| --- | --- | --- | --- |
| Runtime | Dynamic and Static | Dynamic | Static |
| Encoding | RGBA8888 | RGB565 BE | RGB565 BE |
| Realization | Full surface | Tiled | Tiled |
| Logical extent | Preset-defined | 240 × 240 | 320 × 240 |
| Region extent | Full surface | 240 × 16 | 320 × 4 |
| Row bytes | Preset-defined | 480 | 640 |
| Raster region bytes | Preset-defined | 7,680 | 2,560 |
| Payload region bytes | Preset-defined | 7,680 | 2,560 |
| Submission | Selected compatible pair | Synchronous borrow | Synchronous borrow |

These values are specification reference constraints, not a claim that new host compositions have passed connected hardware tests. In particular, the known nRF transfer timing issue and explicit connected-validation gates must not be obscured by successful cross-builds or resource measurements.

### 3.11 Limits of the existing foundation

The current byte-oriented encoded pixel, surface descriptor, payload shapes and full-surface / operation-major tiled realizations are established contracts for the existing raster paths, not evidence that these representations cover every possible presentation implementation. A conversion adapter might accommodate another storage representation, but its correctness, memory cost and sufficiency require evidence. The synchronous one-shot offer, ordered operations, exact text identity and existing containment rules remain authoritative. Do not infer permission to replay producers, retain borrowed views or weaken these semantics from the proposed generalization.

The distinction between logical acceptance and physical completion already exists in SPEC-014 and is a foundation to retain. Whether current contracts can express independently progressing transfers, device readiness and stateful presentation must be inspected rather than presumed. This is a contract-sensitivity analysis, not a verified implementation defect.

### 3.12 Sensitivity of existing contracts to alternative realizations (investigation)

The third sensitivity review challenges the assumption that all presentation consumes pixels supplied by the CPU. The established raster contracts remain valid in their stated domain. The following classification is an audit agenda, not a claim that the implementation has already been generalized:

| Existing boundary | Sensitivity / proposed scope |
| --- | --- |
| `RasterSurface`, `RasterSurfaceDescriptor`, `CanonicalEncodedPixel` | Raster storage and encoding; not mandatory properties of every presentation endpoint. |
| `DisplayPayloadWriter`, `RasterPayloadLimits` | Pixel-region submission and raster capacity; other representations may have different admission units. |
| `EffectiveRasterPresentation`, `RasterBackendEndpoint` | Effective configuration and execution of the existing raster composition; do not silently generalize these types into universal Host inputs. |
| `DisplayTarget` | Existing raster display reservation and transfer semantics; investigate whether a more general semantic endpoint boundary can reuse the relevant guarantees without imposing pixel payloads. |
| `SynchronousFrameEndpoint` and normalized ordered operations | Candidate shared boundary; establish actual dependencies, admission, lifetime and failure compatibility before claiming alternative backend conformance. |

A device may retain a backend-owned derived representation or continue consuming storage after an offer completes. This must not be confused with retaining borrowed operations, repeating a one-shot producer, or replaying an admitted fact. Existing specifications remain authoritative; determine whether a concrete alternative can comply before proposing an amendment. A general Host dependency on raster-specific configuration is a sensitivity risk, not an observed new source defect (T-30–38).

## 4. Proposed architecture (TO-BE)

### 4.1 Architectural vocabulary

| Concept | Proposed responsibility |
| --- | --- |
| Host | Coordinator of an admitted UI stack/session and its lifecycle, operating under the authority granted by its integration |
| Product Composition Root | External or framework-provided assembly authority that selects, provisions and connects product dependencies |
| Integration Binding | Adapts existing or newly constructed components, services and execution authority to the applicable Host contracts |
| Host Stack | A compatible, concretely assembled set of runtime, presentation, input integration, services, resources and policies |
| Platform Integration | Binding to execution environment facilities, independent of a particular display or board |
| Component | Replaceable implementation of a focused integration contract |
| Host Preset | Predefined composition and permitted configuration overrides for a known environment |
| Reference Configuration | Exact pinned combination of components, settings, workload and environment with a defined verification record |

A Host is not necessarily an executable or the owner of the application's main loop. A preset is not a new runtime. A board is not an execution environment, and a display device is not a transport. A reference configuration is not a guarantee for every variant of its preset.

### 4.2 Architecture overview

```mermaid
flowchart TD
    APP[Portable application: views and state] --> API[Host-facing integration API]
    API --> MAC[macOS native Host]
    API --> LIN[Linux display Host]
    API --> ZEP[Generic Zephyr embedded Host]
    MAC --> INF[Shared host infrastructure]
    LIN --> INF
    ZEP --> INF
    INF --> RT[Runtime integration]
    INF --> PR[Semantic graphics / presentation boundary]
    INF --> IN[Input integration / source binding]
    IN --> ENV
    INF --> PS[Platform services / execution binding]
    INF --> RES[Resources and ownership obligations]
    INF --> POL[Policies and capability resolution]
    PR --> BF[Current specialized raster composition]
    BF --> DEV[Concrete display and transport adapters]
    PR -.-> ALT[Alternative conforming realization: investigation only]
    PS --> ENV[OS / RTOS / application execution environment]
    DEV --> HW[Window / framebuffer / display device]
```

The diagram describes functional composition, not a mandatory import hierarchy or a claim that each box becomes a target. The concrete composition root selects and connects components; reusable modules never import the concrete Host or preset. The Host uses existing owner contracts instead of acquiring their semantic responsibilities.

The general Host should coordinate distinguishable models: application semantics, execution, rendering, presentation, input, resources and integration. Input is a sibling integration seam, coordinated with presentation and execution without exposing backend internals (§19). Choices in one model should not unnecessarily dictate choices in another. In particular, a runtime profile does not select a device transport, and an execution binding does not select a raster realization. Investigate whether general Host contracts need concrete `EffectiveRasterPresentation`, `RasterSurfaceDescriptor` or realization-specific types, or whether these can remain inside the existing backend composition and validation boundary. Retain the current endpoint where sufficient; do not invent a replacement merely to make the diagram more abstract.

### 4.3 Proposed reusable infrastructure

Generalize `GiftUIHostConfiguration` by separating framework-level assembly and lifecycle from reference-application composition. Preserve the existing validation, ownership and failure guarantees, while letting applications supply their own model/action/fact bindings and workloads.

The common infrastructure should provide the following coordination functions, through existing semantic owners and the specialized subsystem boundary (§4.7), not a universal sequence of internal graphics stages:

| Area | Proposed responsibilities | Reuse candidate |
| --- | --- | --- |
| Composition | Bind concrete components, dependencies and ownership arrangements | SPEC-015 owner adapters and graph validation |
| Validation | Check structural limits, resource constraints, capability results and cross-component agreement | SPEC-015, SPEC-004, SPEC-013 |
| Lifecycle | Coordinate activation, opportunities, quiescence and ordered retirement | SPEC-009, SPEC-015 |
| Platform binding | Bind wake, clock, scheduling and input without owning the entire application loop | SPEC-009, SPEC-002, SPEC-011, SPEC-015 |
| Reporting | Expose precise assembly failures, resource ledger and health projections | SPEC-003, SPEC-013, SPEC-015 |

Do not move rendering, capability resolution, semantic processing or operational health ownership into a new monolithic Host Core. The common coordinator may invoke these mechanisms but does not redefine them.

### 4.4 Composition paths

Support three paths over the same underlying contracts:

1. **Ready preset:** a minimal entry point for a user who wants a working first screen.
2. **Configured preset:** change documented settings or replace supported components, revalidate, and identify whether the resulting configuration remains within the verified envelope.
3. **Custom stack:** provide concrete components, resources and policies through documented integration contracts and validate independently.

A custom stack must not bypass correctness checks. Conversely, a preset must not use private privileges that are necessary for basic external integration. Compile-time typed composition is preferred for the static path, but the RFC must evaluate generics, typed builders and generated composition before selecting source-level interfaces. Runtime component discovery is not required.

Illustrative API intent, deliberately not compilable or normative:

```swift
// Ready preset
let host = MacOSApplicationHost.make(root: ContentView(), configuration: .default)

// Configured preset
let host = NRF52840DKPreset.make(root: ContentView(), input: customInput,
                               resources: applicationResources)

// Custom integration
let stack = UIStack(runtime: runtime, presentation: presentation,
                    services: services, resources: resources, policy: policy)
let host = ZephyrEmbeddedHost(stack: stack)
```

Actual declarations must preserve scoped ownership, noncopyable storage, typed failures and Embedded Swift restrictions; these sketches intentionally omit fallibility and lifetime details.

### 4.5 Integration into an existing product (proposed)

The preset and custom-stack paths describe how a composition is selected, not who must own the product. An external composition root may already have initialized hardware, provisioned storage, registered callbacks and established execution and power-management services. A Host factory is a convenience assembly mechanism, not a mandatory owner of those facilities. Integration should preserve existing suitable components and the application's control flow; the Host coordinates only the admitted UI session.

| Integration shape | Retained responsibilities | Replacement boundary |
| --- | --- | --- |
| Native application over existing infrastructure | Product startup, SDK, hardware services and drivers | GiftUI application semantics and presentation stack |
| Embedded UI subsystem | Product navigation, business logic, execution and selected services | One explicitly delegated UI session |
| Compatibility replacement (future work) | Existing application and selected source-facing contracts | Adapter plus selected semantic or presentation implementation |
| Progressive adoption (future work beyond bounded subsystem integration) | Unmigrated screens and shared product services | Selected screens or components, with explicit authority transfer |

These shapes are design probes, not four required Host types or delivery commitments. A product may choose the original or replacement implementation at build time; runtime switching, mixed-framework composition and compatibility frontends are not required. The bounded subsystem case should inform the current external integration design without assuming that GiftUI owns all screens, input or product navigation.

An external binding must participate in the same applicable admission, capability and lifetime checks as a preset. Distinguish pre-existing initialized resources from live owners newly constructed by GiftUI; validation must not repeat or undo external initialization. The exact public attachment mechanism remains open (H-01–03, H-08, H-17; T-15–19).

### 4.6 Independent architecture dimensions and minimum composition (proposed)

A composition selects compatible implementations across several dimensions. They are analytical axes, not required generic parameters, enums, modules or a Cartesian product of supported configurations.

| Dimension | Candidate diversity to consider |
| --- | --- |
| Application semantics | Native runtime; compatible external producer; future semantic adapter |
| Execution | Producer-driven opportunities; consumer demand; externally scheduled execution |
| Rendering realization | Software; accelerated or heterogeneous execution; command-based realization |
| Presentation | Transfer of owned regions; transactional physical update; continuous consumption |
| Resource residency | CPU-accessible, shared or device-local resources |
| Device lifecycle | Active, idle, retained output, suspended or powered off |
| Integration | Standalone application, embedded subsystem, replacement boundary |

Static/Dynamic runtime selection does not inherently determine the renderer, transport or scheduling model. Not every combination is meaningful or compatible; validation must establish admissibility rather than assume it.

The minimum conforming composition should expose only services required by its selected contracts. An absent input source, external scheduler, build-time effective capability selection, compact typed diagnostic outcome, or externally stored metadata may satisfy an obligation without adding runtime machinery. These are implementation candidates; preserve current validation precedence, capability ownership, Static finite-storage guarantees and diagnostic semantics. Do not make a universal registry, dedicated task, runtime reflection or optional tooling a prerequisite for a first screen. Verify the actual linked composition rather than infer footprint from module names (T-34–35, T-42).

**Semantic delegation boundary.** A graphics executor may implement rendering and presentation without owning application state, layout, action admission or interaction semantics. A foreign system that independently decides those semantics is not automatically a conforming presentation backend. Distributed UI semantics or replacement of semantic authority would need separate architectural consideration. This boundary also applies to future compatibility frontends; it does not disallow an externally owned application or a conforming alternative producer (T-43).

### 4.7 Host abstraction and controlled composability (preferred direction for RFC design)

#### 4.7.1 Change of organizing principle

The common Host coordinates a compatible session, not the internal sequence of producing and transmitting pixels. It must remain an active coordinator: validate the selected composition, coordinate activation and execution opportunities, respect delegated authority, handle applicable admission and failure outcomes, expose effective capabilities and relevant diagnostics, and coordinate safe retirement. It does not become a passive service locator or assume the semantic responsibilities of runtime, capability resolver, presentation or resource owners.

A graphics/presentation subsystem owns its realization. It may use a raster pipeline, heterogeneous execution or another conforming representation; these are analytical examples, not support commitments. The common boundary should not require a renderer, surface, framebuffer, pixel payload, transport, CPU-accessible graphics memory or specific executor as separately visible stages. Nor should it assume that a new frame offer is the only source of lower-layer progress. A specialized subsystem may use precisely these stages internally and offer focused extension points for them.

```mermaid
flowchart TD
    ROOT[Product composition root / preset] --> HOST[Common Host: session coordination]
    HOST --> UI[UI execution: semantic owner]
    HOST --> EXEC[Execution binding: opportunities and services]
    HOST --> GRAPH[Graphics / presentation: applicable semantic obligations]
    GRAPH --> RASTER[Current raster realization]
    GRAPH -. alternative, not required .-> OTHER[Other specialized realization]
    RASTER --> INTERNAL[Rasterizer / storage / display integration]
    OTHER --> PRIVATE[Realization-specific internal organization]
```

The arrows describe responsibility and composition, not a required runtime call sequence, package graph or newly approved interface. A concrete composition selects a compatible realization; it need not instantiate both branches. The existing runtime-to-endpoint handoff remains authoritative; the Host need not intercept or relay every operation.

#### 4.7.2 Hierarchical composition and variability boundaries

| Level | Consumer / assembly authority | Allowed variability |
| --- | --- | --- |
| Application configuration | Application author | Select a preset, supply application inputs and permitted settings. |
| Host composition | Integration provider or product composition root | Select compatible UI execution, graphics/presentation and execution bindings, with applicable resources and policies. |
| Subsystem composition | Subsystem author or qualified integrator | Replace justified internal components within the relevant realization family, according to its own contracts. |
| Component implementation | Component author | Specialize algorithms, storage, commands, synchronization, transport and device behavior. |

These are levels of responsibility, not four mandatory APIs or layers of indirection. A ready preset and custom composition share applicable guarantees. A subsystem can be concrete and closed internally, or provide a small typed composition surface. Do not expose internal stages solely because they appear in an architecture diagram. A component's conformance within one family does not imply meaningful interchangeability with components of another family. Changes between compositions are normally made at configuration/build time; runtime hot swapping is not implied.

Illustrative type shape only: `Host<Runtime, GraphicsSubsystem, ExecutionBinding>` versus `RasterSubsystem<Rasterizer, Storage, DisplayAdapter>`. The former illustrates a reduced common dependency surface, the latter a possible family-specific assembly. Neither is a selected Swift signature, a required generic arity, nor a promise that every backend uses a native Runtime. Reuse the existing endpoint and owner contracts where sufficient; evaluate typed assembly, generated inputs and dynamic desktop conveniences separately (§12.1).

#### 4.7.3 Common semantic obligations versus local realization

| Concern | Common boundary / semantic owner | Local variability |
| --- | --- | --- |
| Application meaning | Existing runtime contracts for identity, state, actions, layout and operation meaning | Runtime profile and implementation |
| Work handoff | Applicable one-shot producer, admission, acceptance, failure and publication guarantees | Representation, staging, dispatch and realization |
| Execution | Serialized opportunities, callback context, wake and progress obligations | OS/RTOS binding, scheduling and internal synchronization |
| Resource access | Explicit authority, lifetime, completion and retirement obligations | Storage layout, placement, device residency and internal buffer strategy |
| Presentation | Defined responsibility and observable outcomes; do not conflate acceptance, release and physical completion | Transfer, scanout, commands, update policy and device servicing |
| Capabilities | Effective application-facing behavior and required/optional absence semantics | Executor features, internal selection and equivalent fallback |
| Lifecycle and diagnostics | Activation/failure containment, retirement, precise relevant outcomes | Internal initialization steps, recovery and instrumentation |

The table is a candidate responsibility allocation, not a new normative contract. The common boundary must be strong enough to prevent divergent interpretations but no stronger than the shared semantic needs justify. In particular, retaining a backend-owned derived representation is not permission to retain borrowed operations or replay a producer. Existing contracts and Static guarantees stay in force; a genuinely incompatible alternative needs a separate reviewed amendment. Do not add a generic asynchronous execution engine merely to accommodate a possible future implementation.

#### 4.7.4 Alternatives and complexity trade-off

| Architecture candidate | Advantages | Limitations / disposition for review |
| --- | --- | --- |
| Fixed pipeline with replaceable stages | Simple for closely related raster implementations; explicit stage dependencies and capacity analysis | Becomes restrictive if a realization does not have a corresponding stage. Retain as a viable internal subsystem design, not the default universal Host shape. |
| Arbitrary configurable execution graph | Can express diverse dependencies, executors and resource flows | Requires graph validation, scheduling, lifetime management, synchronization, failure propagation and complex diagnostics. No demonstrated need to make this common machinery; not preferred for current scope. |
| Fixed semantic boundaries with specialized internal pipelines | Localizes realization complexity and permits independent providers; supports curated static assembly and specialized implementations | Requires precise common obligations and clear compatibility responsibility. Preferred working direction, subject to RFC review and evidence. |

The trade-off is qualitative, not measured. A weak common contract risks inconsistent semantics and fragmented integrations; an over-specific one risks reproducing the current raster implementation as a universal requirement. A specialized subsystem may legitimately use an execution graph internally if its own needs justify it. Do not prohibit useful local designs to keep the common Host simple.

#### 4.7.5 Rules for controlling complexity

- Introduce a public extension point only for an identified independent consumer, replacement or reuse scenario with an explainable owner, semantic obligation and verification strategy. Keep tightly coupled implementation details private until evidence supports separation.
- Prefer curated valid combinations and typed/static composition where suitable. Reject unsupported combinations explicitly rather than constructing an arbitrary dependency graph or relying on runtime discovery. Capability resolution remains an architectural obligation, not necessarily an on-device runtime engine.
- The subsystem author verifies internal compatibility; the integration provider verifies the chosen composition; the application author chooses requirements and configuration; GiftUI maintains common contracts and named reference configurations. The Host checks facts available at its boundary rather than promising to prove arbitrary internal behavior.
- Preserve minimal conforming composition and external ownership. No mandatory registry, reflection, global service locator, generic stage scheduler or unused device infrastructure. Qualify the actual Embedded Swift build and linked dependencies rather than asserting zero overhead from the type design.
- Keep the existing raster path working and understandable. A proposed seam that forces unnecessary rewriting, copying, dummy surfaces, extra allocation or an artificial pipeline stage onto today's reference implementations is a negative design signal.
- Add new mechanisms when an accepted requirement or concrete investigation demonstrates need. Reserve architectural freedom now without selecting hypothetical future GPU, command, resource scheduler or compatibility frontend APIs.

#### 4.7.6 Practical success and failure signals

A new conforming realization should ordinarily be implemented as a new subsystem and composition, without changing portable UI, common Host behavior or unrelated supported integrations. This is a design objective, not an unconditional promise for all possible future semantics. If the existing common contract cannot represent a legitimate required behavior, investigate whether the contract or the proposed realization is at fault; use the established decision process rather than weaken invariants implicitly.

Conversely, if adding a realization requires a growing list of realization-specific Host cases, generic parameters, mandatory dummy components or changes to unrelated runtime semantics, the boundary needs review. If the abstraction substantially complicates the existing reference stack for a hypothetical future backend, prefer the simpler implementation and retain the issue as an explicit extension investigation. See §14 for four bounded probes and §15.7 for decision routing.

## 5. Proposed presentation architecture and reuse inventory

### 5.1 Reuse layers

| Functional unit | Proposed reuse classification | Established foundation / action |
| --- | --- | --- |
| Portable geometry and color | Universal contract | Reuse GiftUI; do not duplicate nominal values |
| Render operation stream | Universal contract | Preserve RenderCore and Execution boundary |
| Stream validation and reservation coordination | Shared implementation candidate | Reuse/examine BackendIntegration |
| Canonical pixel encoding | Shared implementation | Reuse SurfaceCore/RasterCore; RGBA8888 and RGB565 BE |
| Checked addressing, stride and storage views | Shared implementation candidate | Extract only after source audit |
| Rectangle/glyph/stroke coverage and clipping | Shared implementation candidate | Preserve SPEC-014/SPEC-012 semantics; audit actual duplication |
| Full-surface realization | Configurable implementation | Retain existing realization |
| Operation-major tiled realization | Configurable implementation | Retain existing bounded realization |
| Raster storage | Configurable implementation | Owned, fixed or caller-supplied as profile allows |
| Payload writer/session mechanics | Shared or configurable implementation candidate | Reuse DisplayCore contracts; examine repeated mechanics |
| Display target | Replaceable integration | Implement narrow target contract for platform/device |
| Device adapter and transport | Replaceable integration | Separate controller behavior from access mechanism where useful |
| Text resources | Shared contracts, configurable assets | Preserve exact compatible metrics and raster views |

Common semantics are mandatory for conforming implementations; sharing an implementation is desirable only when it preserves bounded cost and platform requirements. An accelerated backend need not use software raster algorithms, but must satisfy the established endpoint semantics or a future explicitly approved extension.

### 5.2 Functional presentation path

```text
SynchronousFrameEndpoint (SPEC-009)
  └─ BackendIntegration: validate / reserve / consume / dispose
       ├─ RenderCore operation contracts
       ├─ Raster realization
       │    ├─ Shared coverage, clipping, glyph and encoding algorithms (candidate)
       │    └─ Full-surface or operation-major tiled storage strategy
       ├─ SurfaceCore: descriptor and writable storage boundary
       ├─ TextResources: exact metrics and raster resources
       └─ DisplayCore: target / writer / reservation / transfer / health
            └─ Concrete display integration
                 └─ Device-specific transport or native presentation mechanism
```

This is a composition view, not a literal call graph or target import graph. In particular, display ownership and raster storage may interact during a frame under current SPEC-014 rules.

### 5.3 Pixel and storage separation

Keep canonical encoding independent of device identity. Distinguish logical color, canonical encoded pixels, addressing and stride, storage, payload framing and physical transport. A device-side byte-order or format conversion, if needed, must be explicit, compatible with the selected effective configuration and separately accounted; it cannot silently replace canonical output semantics.

Separate coverage algorithms from storage realizations where practical. Do not generalize to arbitrary replay, tile-major rendering, alpha compositing or asynchronous tiled transfers without a separate contract review. Full-surface and tiled paths must retain exact golden equivalence. Evaluate generic specialization, code size, RAM, stack and throughput before extracting a shared raster implementation.

### 5.4 Representation and presentation independence (proposed)

| Concern | Responsibility / distinction |
| --- | --- |
| Logical color and sample encoding | Portable color meaning versus quantized sample value |
| Storage layout | Packing, addressing, stride, alignment, bit order and capacity; not necessarily one independently addressable byte sequence per pixel |
| Raster realization | Compute the correct final samples in accordance with ordered operations and clipping |
| Image storage | Maintain the required working image or region state, where needed |
| Payload encoding and transfer | Frame and move data to an endpoint under explicit access and lifetime constraints |
| Physical presentation | Decide when and how accepted output becomes visible; maintain device-specific state and readiness |

These are independent responsibilities, not a requirement for six new modules. Current canonical encodings, payload writer and realizations remain the reference implementations. A future packed representation might require read-modify-write and boundary alignment; the present byte-count-per-pixel model must not be treated as universally adequate. Distinguish logical damage, raster work region, transfer region and physical update region. Any widening must preserve unchanged content and have a valid source for it; never reinterpret established clipping or damage rules to permit corruption.

An endpoint may need to stage multiple transfers before a physical update, or retain device-local knowledge of previous output. Distinguish desired output, accepted presentation, last known presented output and device operational state. A failed physical update may invalidate knowledge of presented output without rolling back admitted application facts. Recovery belongs to the presentation/health owner, subject to existing failure and one-shot rules. A new stateful or packed pipeline requiring changes to SPEC-014 is follow-up design, not part of initial Host delivery. Evaluate whether a narrow adapter suffices before proposing contract amendments; avoid mandatory intermediate full images, arbitrary command replay or a universal pixel format abstraction.

### 5.5 Reusable presentation infrastructure and producer boundaries (investigation)

Distinguish semantic replacement (using the GiftUI runtime) from presentation replacement (reusing compatible lower-level machinery while retaining a foreign semantic owner). The existing backend dependency direction is a useful starting point; audit whether common assembly, configuration and validation unnecessarily require model/action binding, root views, view graphs or runtime-specific storage for consumers that do not use them. This does not imply that the full Host can already operate without a GiftUI runtime, nor that runtime admission rules may be bypassed.

The established synchronous one-shot producer contract remains authoritative. A persistent imperative drawing API may accumulate mutations across calls, retain image state or require readback; it is not automatically representable as a single borrowed operation stream. An alternative producer must establish ordering, frame boundaries, failure/abort behavior, bounded storage, ownership and lifetime before it can use the current endpoint. Do not retain borrowed operations or replay a producer to emulate such behavior.

Candidate future approaches include bounded recording with explicit capacity failure, an independently owned persistent surface, an adapter over complete image output, or higher-level semantic translation. Compare semantic coverage and resource overhead before choosing; none is accepted or required now. If a concrete integration cannot satisfy existing contracts, route the necessary change to the relevant semantic/backend owner rather than weakening the general Host contract (T-20–21).

### 5.6 Alternative realization and demand models (investigation)

The reference flow in §3.5 is a raster implementation, not a universal physical pipeline. Compare three illustrative realization paths: ordered operations to raster samples and transferred regions; ordered operations to prepared storage consumed continuously; ordered operations to owned device commands and a device-side graphical representation. A backend may combine these paths. The common Host should not require a CPU-local framebuffer, raster descriptor or pixel payload when the applicable semantic endpoint obligations can be satisfied otherwise (T-35).

**Producer and consumer progress (T-31).** In the reference model the runtime offers work. A lower subsystem may independently request prepared data by a deadline, including while no new UI state is dirty. Such demand must be serviced by an appropriate owner, using compatible owned data or a separately specified realization. It must not implicitly call the UI producer again, invoke runtime work from an interrupt, retain borrowed operations or replay old semantic work. A memory-saving realization that requires repeated derivation without retained data is an open backend question, not an exception to SPEC-009.

**Heterogeneous execution (T-32–33).** A renderer may dispatch operations to software and specialized executors. Distinguish logical painter order, submission order, completion order and visibility of writes to subsequent consumers. For example, a hardware background fill must become available before a dependent software glyph operation, and those glyph writes must be visible before a later hardware operation reads them. Investigate synchronization, coherence, execution context and failure containment. The result must satisfy the applicable geometry, clipping, damage, glyph and stroke semantics. A software fallback is admissible only when its semantics, access rights, storage and execution limits are compatible; do not silently substitute approximate output or allocate a hidden intermediate surface. Unsupported mandatory behavior requires the applicable incompatibility or failure outcome. No universal render graph or dynamic executor dispatcher is selected here.

**Owned derived representation (T-36).** A backend may need to retain a representation independently derived from a valid producer invocation, including device-side commands or resources. Its capacity, ownership, dependencies, invalidation and permitted reuse require explicit contract evidence. Distinguish such representation from borrowed IR and from semantic replay; the current one-shot producer contract remains unchanged. Do not claim that arbitrary persistent command caching is already allowed.

**Backend-specific work admission (T-38).** The reservation must match the actual form of work and preserve its existing promise before invoking the producer. Pixel bytes, region counts and raster workspace describe one realization. Command expansion, staging capacity, queue slots, resource residency and dependencies may bound another. One normalized operation need not correspond to one executor command. Examine whether the current header and workload facts can establish a sufficient bound; candidate alternatives include conservative preflight bounds and bounded staging with a contract-defined failure disposition. Never rerun the producer, permit ordinary mid-frame backpressure to invalidate a reservation, or refuse a logically accepted frame merely because capacity was underestimated. Any alternative failure semantics require review by the existing contract owners.

These investigations refine T-01–07 and T-20–21. The current delivery does not require an accelerated renderer, a command backend, a new demand-driven realization or changes to approved raster semantics.

## 6. Platform, board, device and transport integration

### 6.1 Distinct layers

| Layer | Responsibility | Example |
| --- | --- | --- |
| Host | Lifecycle and stack coordination | ZephyrEmbeddedHost |
| Execution environment | Clock, scheduling, wake, serialized execution binding | Zephyr integration |
| Board/BSP | Wiring, device selection, peripheral provisioning and board revision | nRF52840 DK preset |
| Device adapter | Controller initialization, region update semantics, health and completion | TFT display adapter |
| Transport | Access to a bus or native presentation facility | SPI, GPIO, DMA, framebuffer mapping |

These are conceptual ownership boundaries, not necessarily a vertical dependency chain. A board preset assembles selected components, while a device adapter may work across boards and environments. A transport contract can be scoped to a device family; GiftUI need not define a universal HAL.

### 6.2 Delegated platform services

Proposed focused services include monotonic clock, scheduler, wake integration, normalized input and execution binding. Use the existing `ExecutionWakeRequester` and portable input contracts rather than introducing competing definitions. The platform binding must preserve the canonical wake-reason set, non-reentrant notification and serialized opportunities. Clock, scheduler and input are independently replaceable for testing; no mandatory large Platform protocol is implied.

Platform services provide mechanisms; capabilities describe compatible stack properties. Do not merge these concepts or add arbitrary service discovery to the closed capability vocabulary without explicit review.

Define execution binding by its guarantees rather than a threading implementation: serialization, permitted call and callback contexts, non-reentrancy, wake delivery, visibility of completion facts, registration and lifetime. A dedicated task, main loop or externally coordinated execution can satisfy these guarantees where supported. Serialization does not itself imply core affinity or permission to enter runtime from an interrupt. Any cross-context delivery must preserve admission order and bounded storage under the existing contracts.

### 6.3 Device and transport independence

A display vendor should be able to implement the device-facing behavior once and inject a transport satisfying its ordering, configuration, completion and resource-access requirements. For example, a controller adapter may use a Zephyr SPI bridge and a test transport, or a Linux SPI bridge where appropriate. It must not assume that a specific board, OS or bus instance is globally available.

A concrete implementation may adapt an existing OS display API directly instead of creating unnecessary controller and transport layers. For example, an existing Linux framebuffer driver may already encapsulate device control.

### 6.4 Generic bring-up and hardware configuration

A generic platform Host is a reusable integration path, not a claim of support for every board. For Zephyr, prefer adapting existing device/display, input and timing facilities where their semantics satisfy GiftUI's contracts. The application or board package supplies hardware selection, wiring, bus configuration and externally managed resources through the platform's normal configuration mechanism. Do not duplicate a device-tree system or force a direct SPI/I2C abstraction where the OS already exposes a usable display device. A direct controller adapter is an alternative where the platform display API cannot express required semantics.

Distinguish board definition (hardware facts and provisioning), device adapter (device behavior), transport binding (access mechanism), preset (composition and permitted overrides), and reference configuration (exact verified instance). A board vendor may provide any subset; a display vendor need not supply a whole Host. Changes to pins or rotation within supported bounds are configuration; changing transport, buffering or controller may require composition; a new execution mechanism may require porting. Classification depends on contract impact, not the number of changed fields.

### 6.5 Cross-language integration

Allow thin Swift adapters over existing C or C++ drivers and platform APIs. Map errors, ownership, calling conventions, buffer lifetime and completion explicitly. Validate one real foreign-driver path and its build/link configuration. A language-neutral frontend, dynamic binary plugin system or universal foreign ABI is not a prerequisite.

Existing firmware should also be able to drive the UI through a narrow lifecycle boundary where required.

A foreign integration's feasibility also depends on source, compiler target, linking/ABI, runtime and hardware compatibility. An unsupported compiler target is a feasibility gap, not evidence that the Host abstraction is wrong. Do not promise arbitrary language or architecture support.

Reusing a foreign driver from Swift and calling GiftUI from foreign firmware are separate interoperability directions. A source-level bridge compiled with a pinned toolchain may suffice; a stable binary ABI is not implied. A native Swift conformance or thin bridge should express the same semantic obligations, including callback context, failure, buffer lifetime, thread/interrupt restrictions and shutdown. No foreign implementation should be required to expose arbitrary Swift generic types. Qualify actual compile/link paths and distinguish bridge code from application-specific initialization.

### 6.6 Reuse depth and externally controlled execution (proposed)

Integration can bind at an existing high-level display abstraction, a device interface or a lower transport interface. Choose the highest suitable boundary that preserves required semantics, health, ownership and completion; do not require direct bus access merely because the reference adapter uses it. Similarly, existing input normalization, text metrics/glyph resources, image resources, diagnostics and power coordination may be reused where compatible with their respective owners. In particular, a foreign font provider must satisfy the existing text resource metrics and raster/lifetime contract, not merely supply similarly named glyph functions. Product storage, document parsing and business services remain outside Host ownership.

Execution binding must account for an already active product UI scheduler, not only the underlying OS. Investigate whether external opportunities suffice without creating an additional task, which calls can block, callback context and reentrancy, external lock assumptions and the progress mechanism for completions while the UI is inactive. Avoid synchronous waits that depend on callbacks requiring an execution context or lock held by the caller. No universal lock manager or new scheduler is proposed; document the obligations of each supported binding and prove that required progress remains possible (T-22–23).

### 6.7 Independent lower-layer servicing (proposed)

Execution bindings must distinguish application/UI opportunities from lower-layer completion, consumer-driven demand and periodic device servicing (T-31, T-39). The latter may need progress even when the runtime is idle or the UI session is inactive. Identify the owner, required context, progress conditions and externally provided service (for example an autonomous peripheral or existing device driver). Where an execution binding participates, it must not sleep indefinitely while an obligation it owns remains due. Conversely, no mandatory Host task or timer is needed when the external owner already provides the required progress. Consider deadlines and failure reporting as contract properties of the relevant integration, not new general timing budgets. Do not duplicate scheduler, power manager or peripheral servicing logic.

## 7. Target host compositions

| Aspect | macOS native application Host | Linux display Host on Raspberry Pi | Generic Zephyr embedded Host on nRF52840 |
| --- | --- | --- | --- |
| Execution environment | Native macOS application/event loop | Linux application execution | Existing Zephyr firmware execution |
| Runtime profile | Dynamic and Static reference paths | Dynamic reference path | Static reference path |
| Raster path | Full-surface RGBA8888 | Tiled RGB565 BE | Bounded tiled RGB565 BE |
| Storage | Profile-appropriate memory | Bounded region storage | Fixed or caller-provided storage |
| Presentation | AppKit/native window adapter | Linux framebuffer adapter | Display target using board-provided driver/transport |
| Scheduling | Native event integration | Linux scheduler/wake adapter | Zephyr scheduling or application-provided binding |
| Input | Native pointer normalization | Linux input normalization | Board-provided input normalization |
| Preset identity | macOS reference variants | Raspberry Pi reference preset | nRF52840 DK + TFT reference preset |

The table states the proposed initial selections, informed by the existing specifications. It is not a requirement that every Host support every runtime, encoding or realization.

### 7.1 macOS

Provide a native application Host suitable for rapid library development and ordinary application integration. A standalone window convenience and embedding in an existing app are potential integration modes; decide the minimal supported path in the RFC. The native Host is not synonymous with the future hardware-aware Simulator.

### 7.2 Linux

Keep Linux execution and display integration independent of Raspberry Pi board identity. The Pi preset supplies the known display, input and resource configuration. Preserve the existing ARMv6/PiScreen reference evidence boundaries. A replacement Linux display target should not require rewriting runtime or Host coordination.

### 7.3 Zephyr

Keep the generic Host independent of nRF52840, the DK and the TFT controller. Support application-supplied peripherals and execution opportunities without assuming ownership of the firmware main loop or every RTOS task. Retain bounded storage, existing synchronous tiled handoff and exact compiler/ABI requirements for the reference build. A Zephyr build system and Swift/C bridge strategy must be qualified rather than assumed portable across all Zephyr targets.

## 8. Ownership, lifecycle and completion

### 8.1 Resource arrangements

| Arrangement | Responsibility |
| --- | --- |
| Owned | Host or component constructs and releases the resource under its contract |
| Borrowed | External owner provides a valid resource for the required lifetime; Host releases its access, not the resource itself |
| Shared managed | External arbiter provides bounded, synchronized access to shared resources |

Examples include framebuffer memory, text assets, bus handles, DMA buffers and scheduling facilities. Shared SPI access by display, flash and SD card should be arbitrated by the external owner or platform service; GiftUI must not claim exclusive ownership of the entire peripheral merely because a display uses it.

Each integration must declare ownership, initialization prerequisites, permitted operations, lifetime, completion/cancellation semantics and release obligations. The RFC must determine how these are represented without imposing unnecessary runtime bookkeeping on static targets.

Resource suitability also depends on placement, alignment, accessibility by the selected consumer or transfer mechanism, and lifetime across asynchronous work. Total available bytes alone do not prove a particular storage request can be fulfilled. Identify the allocator/provisioner, memory domain and access properties where relevant. Separate runtime-only, whole UI-stack and whole-application resource guarantees, including initialization versus steady-state operation and externally provisioned storage. This is an investigation of guarantee scope, not permission to weaken the existing Static zero-heap contract.

For application and graphics assets, apply these arrangements only under the relevant semantic contract; the current SPEC-005 immutable Host-owned package remains authoritative. See §23 for provisioning, readiness and independent storage/access authority.

### 8.2 Common lifecycle

```mermaid
stateDiagram-v2
    [*] --> Configured
    Configured --> Validating
    Validating --> Invalid: rejected
    Validating --> Valid: all gates pass
    Valid --> Activating
    Activating --> Active: success
    Activating --> Failed: contained failure
    Active --> Quiescing: stop or terminal failure
    Quiescing --> Quiescent: drain and release
    Invalid --> [*]
    Failed --> [*]
    Quiescent --> [*]
```

Proposed common sequence: configure; validate inert facts; construct new live owners only after validation; attach eligible externally provisioned dependencies; activate; operate via serialized opportunities; quiesce; release or detach according to authority. Construction and activation boundaries, failure states and mandatory effects must remain reconciled with SPEC-015.

Stop new admission and callbacks before releasing backing; finish or safely abandon outstanding lower-owned transfers; retire registrations and routing state; release resources in dependency order; reset profile storage only after quiescence. Partial activation failure must release only successfully acquired resources and preserve original failure information. Do not equate logical frame acceptance with physical completion or allow restart through stale identities.

The RFC should support platform-driven, host-driven or application-driven execution as required by the named targets. Controlled manual opportunities serve testing. It need not provide all modes on every platform.

### 8.3 Independent execution and presentation progress (proposed)

Application fact admission and processing, UI update opportunities and physical presentation pacing are distinct concerns even if one scheduler implements all three. Preserve SPEC-009's admitted-fact and one-shot semantics: dirty intent and wake reasons may coalesce; admitted facts may not be silently discarded. A slow or temporarily unavailable presentation endpoint need not show every intermediate state. Any progress, deferral, bounded backlog or rejection policy must be reconciled with existing admission and retry rules; normal backpressure is not inherently an operational failure. Do not promise independent application progress under all conditions before reviewing the existing execution contract.

| Observation | Meaning to establish in the applicable endpoint contract |
| --- | --- |
| Frame accepted | Responsibility transfers at the specified logical handoff |
| Buffer released | Particular backing memory is safe for reuse |
| Transfer completed | The specified data movement has finished |
| Physical update completed | Device reports completion of the relevant presentation operation |
| Device ready | Endpoint can accept the next relevant operation under its policy |

These observations need not occur in the same order or all be observable on every device; no new mandatory public callbacks are implied. Specify which owner can report each fact, what evidence is available, and which resources remain live. Test delayed completion, readiness changes, expected backpressure, and a failure after logical acceptance. Preserve existing cancellation/retirement guarantees and avoid releasing backing memory on the basis of unrelated completion facts. An endpoint may report physical state as unknown when it cannot establish it.

### 8.4 Attachment, authority and subsystem boundaries (proposed)

Construction, provisioning, initialization, attachment, activation and detachment have different effects. A resource can be owned by the product, already initialized and borrowed by a Host; the Host may register its own session callbacks without acquiring authority to reset or deinitialize the device. Record preconditions, permitted operations, registration ownership, rollback obligations and who supplies completion progress. On failed attachment or activation, undo only acquired session effects; do not roll back unrelated product startup. Existing SPEC-015 validation and lifetime ordering remains authoritative until reviewed amendments.

| Authority | Question to resolve |
| --- | --- |
| Resource ownership | Who owns and ultimately releases the object or backing? |
| Initialization authority | Who may initialize, reset or deinitialize it? |
| Execution authority | Who admits work and provides serialized opportunities and completion progress? |
| Presentation authority | Who may change the logical/physical output, and when? |
| Input routing | Who selects the receiving session and handles stale or pending input? |

A synchronized peripheral lease does not itself grant the right to overwrite a shared display. For a bounded UI subsystem, external coordination may grant exclusive presentation access for its session, route input to it and withdraw access after safe quiescence. Investigate how pending transfers, callbacks and display-state validity are handled at this boundary. The Host need not implement the product's navigation or a multi-framework compositor. Simultaneous presentation and generalized screen switching remain future work; the initial contract should simply avoid requiring ownership of the entire product UI (T-16–19, T-22).

### 8.5 Continuous consumers, residency and independent device lifecycle (proposed)

| Resource access shape | Safe reuse condition |
| --- | --- |
| Transaction-scoped borrow or transfer | Applicable completion/cancellation guarantee and no other outstanding access |
| Continuous consumer (e.g. repeated scanout of prepared output) | Confirmed replacement, detachment or cessation of access, plus retirement of any other consumers |
| Device-resident representation or resource | All dependent work retired and residency/handle validity established by its owner |
| Shared executor or memory service | Managed access and outstanding work obligations satisfied; availability remains subject to other consumers |

A logical frame may be accepted or physically presented while a lower consumer still accesses its storage. For example, a prepared image may remain in use until a replacement has actually been selected. Neither submission, a generic frame-completed indication nor UI inactivity proves retirement. If the external product retains the last image after UI shutdown, define the transfer or continuation of ownership and safe storage lifetime explicitly; do not return storage still in use. Preserve existing termination and borrowed-resource guarantees; this is a candidate extension boundary, not a new restart or shutdown policy (T-30).

A resource can reside in a different address space and be referenced through a device-specific handle instead of a CPU pointer. Establish owner, residency, dependencies, access properties, placement and invalidation; a reset may invalidate device contents even while a local handle remains allocated. Release of local metadata and retirement of remote storage are distinct. Do not introduce a universal resource manager or assert that the existing raster storage API supports every resource class (T-37).

UI idle, inactive UI session, retained presentation, device suspension and power removal are distinct states. A product may preserve an image while UI execution ceases, or require restoration of presentation state/resources after power transitions without any change to application state. Establish which obligations are delegated, which survive a session, how loss of device state is reported and how recovery preserves semantic authority. Do not require Host to own system power management; full suspend/resume and device restoration policies remain future design unless required by the accepted reference scope (T-39–40).

Shared resources include execution services, accelerators and memory bandwidth, not merely storage and buses. Distinguish capacity, access authority, current availability, service guarantees (if any) and contention. A granted access right does not imply exclusive capacity or a latency bound. The existing product may own arbitration. No general QoS scheduler or contention model is selected; investigate relevant ownership and progress facts now and defer detailed performance modeling (T-41).

## 9. Validation, diagnostics and resource evidence

### 9.1 Proposed validation model

The following stages are conceptual groups, not a replacement for SPEC-015's normative validation order:

| Group | Checks |
| --- | --- |
| Structural | Required roles, acyclic dependencies, profile compatibility, ownership arrangements |
| Resource/workload | Producer and runtime limits, concrete storage, exact text resource compatibility, resource ledger |
| Capability | Typed requirements, contributions, host policy, pure resolution once |
| Reconciliation | Match immutable effective configuration to actual endpoint and selected component contracts |
| Operational binding | Prove activation, wake, input, completion and teardown behavior using dedicated evidence; an inert graph pass is insufficient |

Distinguish pure startup validation from operational probes. If live hardware initialization is needed, perform it in activation with explicit failure containment; do not disguise side effects as pure validation. Static composition must remain bounded and fail deterministically. Neither a passed capability gate nor a matching Swift type substitutes for workload sufficiency.

### 9.2 Diagnostics

Extend the existing assembly report and typed failure mappings to identify the limiting component, contract/constraint, required and available values where meaningful, configuration provenance and responsible support owner. Preserve the original failure and its mandatory containment. Human-readable reporting and support metadata may be generated off-device; diagnostics must not control correctness.

Example (illustrative): a requested RGB565 region needs 7,680 bytes but the selected raster store provides 2,560 bytes. Report the failed capacity comparison and selected components; a smaller region is a possible user-selected correction subject to full revalidation, not an automatic fallback.

### 9.3 Resource evidence

Preserve per-owner accounting of actual allocated bytes, alignment, lifetime, peak overlap and linked placement.

Resource facts should also identify the applicable memory domain, access properties and provisioning obligations where relevant; a byte total must not be interpreted as proof of suitability. Record whether a guarantee concerns the runtime, assembled stack or entire application, and which phases it covers. Distinguish declared ceilings, calculated requirements, measured consumption and proven target fit. Account for all metadata, control state, transport storage, allocator overhead and stack/IRQ overlap. Never double-count aliased storage or assume aliasing without lifetime proof. New composition must not relax existing target-specific resource limits or timing gates by default.

### 9.4 Capability integration as a Host responsibility (proposed)

The Host composition path must arrange collection, resolution and exposure of effective capabilities using the existing `GiftUICapabilities` owner. It does not implement a second resolver. Required application features and optional features should be distinguished: an unsatisfied mandatory requirement blocks the applicable composition; an optional absence is represented explicitly and permits an application-selected supported alternative. Exact application-facing representation and extension policy remain open. Component claims are inputs, not effective results. Configuration changes requiring different effective results require revalidation; mutable display health remains separate. Keep delegated services (mechanisms such as clock) distinct from capabilities (properties of the compatible stack).

The RFC should classify existing raster-presentation negotiation versus any proposed application-facing vocabulary.

In particular, separate functional capability, structural/resource constraint, selected policy and mutable operational health. An available feature does not imply that it can be exercised at every instant; a busy device is not necessarily a missing capability. Keep user-facing features separate from implementation-only representation choices unless the application genuinely needs to depend on them. Do not assume current SPEC-004 already supports arbitrary third-party feature declarations. Review compile-time and runtime availability for Static and Dynamic separately, including how an unavailable optional feature is represented without introducing unbounded storage or unsupported runtime discovery.

For external integration, distinguish the original component's capabilities from those actually exposed by its adapter and the effective capabilities resolved for the assembled stack. Do not advertise a source-system feature that the binding cannot provide. Compatibility coverage (how much of another interface or behavior is preserved) is separate from both effective capabilities and mutable health; any future compatibility tooling should report it separately rather than extend the resolver into a migration engine (T-24–25).

### 9.5 Resource observability versus resource-accounting infrastructure

The Host design needs integration seams for resource facts now, but a new comprehensive accounting engine, optimization tooling and numerical acceptance budgets are not part of this working paper's proposed Host delivery. Existing approved resource and zero-heap requirements are not waived; any change requires explicit amendment. New numerical performance or memory thresholds should be decided in the dedicated resource/optimization work, not invented as Host RFC approval gates.

| Information kind | Example | Treatment |
| --- | --- | --- |
| Declared | Driver reserves a fixed DMA region | Record source, configuration, owner and units |
| Derived | Configured stride × region height | Calculate with checked arithmetic and stated assumptions |
| Estimated | Transfer or rendering cost model | Label assumptions and uncertainty; future tooling |
| Measured | Linked section size or target stack observation | Record target, build, workload and measurement method |
| Unknown | Opaque driver internal allocations | Explicitly incomplete, never zero |

Preserve an inspectable description of composition separate from activation where feasible; it may be build-time metadata rather than device reflection. Resource facts may originate in Swift or foreign components. Track ownership, shared access and lifetime to prevent double-counting or unjustified aliasing. Distinguish bytes, exclusive reservations (DMA channels/pins), operational costs (CPU/bus time) and binary footprint; these are not one additive budget. A generic bring-up may have incomplete observability; a production integration can supply progressively stronger evidence. Completeness of resource reporting is distinct from functional compatibility and support status. Do not mandate instrumentation in the production hot path merely to enable future tooling.

### 9.6 Resource evidence across replacement boundaries (proposed)

For future analysis, identify the baseline product, selected Host stack, adaptation overhead (including extra copies, bridges and registrations), coexistence peak and resulting whole-product footprint. Incremental cost is a comparison against an identified baseline, not the sum of all Host-owned bytes. Shared resources must be attributed without double counting; mutually exclusive lifetimes must be demonstrated rather than assumed. Compare matched workload, target, configuration and build identities; mark opaque allocations unknown. No new measurement infrastructure, comparative budget or numerical acceptance threshold is required by the Host RFC (T-26).

### 9.7 Realization compatibility and minimum evidence (proposed)

Application-facing capabilities express supported UI behavior. Executor-specific operation support, available acceleration, fallback admissibility and storage/residency constraints are composition facts; executor selection is a policy; temporary availability and fault state belong to operational health. Do not expose every executor feature as an application capability, nor advertise behavior based only on an accelerator's presence. Preserve the existing resolver and effective reference raster result; any additional contribution vocabulary requires review of SPEC-004. A candidate composition must establish the full required operation semantics and admissible realization, including any fallback (T-33–35, T-38).

Resource evidence should distinguish retained or continuously consumed storage, device-resident resources, command and staging capacities, shared executor access, bandwidth contention and any restoration overhead relevant to the actual configuration. Identify attribution and overlapping lifetimes; do not add device-local bytes to CPU RAM totals or count a shared allocation twice. Unsupported or unknown information remains explicit. Detailed models, measurements and optimization advice belong to later resource-accountability work; no new numeric budgets or mandatory telemetry are introduced. Build-time evidence can satisfy appropriate obligations without embedding the analysis machinery (T-30, T-37–42).

## 10. Testing and support infrastructure

### 10.1 Controllable integration seams

Provide reusable test implementations for clock, scheduling/wake, scripted input, recording presentation, controlled transfer completion and fault injection. Use the same runtime and backend contracts as production. Observe recorded state and frames at defined logical points, distinguishing accepted frame from physical display completion. Reuse canonical recording and golden raster fixtures where available.

| Evidence level | Meaning |
| --- | --- |
| Component conformance | Focused contract and negative cases pass |
| Stack compatibility | Named assembly passes structural, resource and capability validation and relevant integration checks |
| Off-board integration | Repeatable interaction, lifecycle, state and frame evidence without target hardware |
| Connected hardware | Physical transfer, timing, target resource and device behavior verified on exact configuration |

Off-board testing is not a claim of hardware simulation fidelity or connected conformance. A full Simulator remains Future Work. See §§20–21 for prospective tooling and external development infrastructure sensitivity reviews, including candidate refinements to existing boundary probes.

For test design, distinguish admitted facts and resulting application state, ordered normalized operations, encoded output and storage layout, presentation acceptance, resource release, transfer completion, readiness and physical output. Compare like boundaries with like; equal render streams do not prove equal physical output, and a successful transfer does not prove a visible update. Use deterministic fixtures to exercise delayed acceptance/completion, backpressure and unknown device state where the current contracts permit; this is not a hardware emulator requirement.

### 10.2 Distribution and support metadata

Separate runtime capability facts from build-time and release metadata. A component or preset should identify its version/revision, contract compatibility, dependency pins, applicable environment/toolchain, declared constraints, verified combinations, test evidence and support owner. Reference manifests should distinguish exact configuration identity, allowed overrides, verified scope and evidence revision.

Include processor/target architecture, compiler and target settings, SDK/RTOS revision, relevant build/link inputs and memory configuration where they affect compatibility. Separate source, build, link, runtime and hardware validation; evidence at one level does not automatically establish the others.

Proposed compatibility distinctions:

- **Contract-conforming:** a component satisfies the integration contract to the extent demonstrated by evidence.
- **Stack-compatible:** a named combination passes relevant assembly and integration checks.
- **Reference-validated:** an exact pinned configuration passes its declared reference checks, with off-board and connected evidence explicitly distinguished.

Support ownership is separate from technical compatibility. Third-party releases can be compatible without being maintained by GiftUI. A changed dependency or board revision invalidates only evidence whose assumptions changed, but affected checks must be identified and rerun before claiming continued verification. Maintainer succession requires release authority transfer, reproducible checks and adoption by a separate consumer; metadata alone does not establish that transfer.

No central registry or on-device package discovery is required. Ordinary versioned packages, manifests, pinned dependencies and reproducible scripts may suffice initially.

### 10.3 Replacement boundaries and comparative evidence (proposed)

Describe which original responsibilities, interfaces and dependencies are retained, adapted or replaced, the versions involved and the observed compatibility scope. A successful build or a working screen is not proof of complete behavioral equivalence. Where a matched control exists, compare equivalent input/action sequences, application outcomes, render or presentation observations and failure/lifetime effects. Record intentional differences, unsupported behaviors and unknowns. For bounded attachment tests, use existing deterministic fixtures to check external resource validity, callback retirement, authority and input routing. Differential migration automation and comprehensive resource profiling remain future work (T-28–29).

### 10.4 Architectural diversity and validation configurations (proposed method)

Distinguish supported reference configurations from architecture validation configurations. The latter are bounded thought experiments, contract fixtures or separately authorized prototypes selected to test a specific architectural assumption, not to enlarge the support matrix.

| Aspect | Reference configuration | Architecture validation configuration |
| --- | --- | --- |
| Purpose | Demonstrate a supported integration outcome | Challenge a boundary or discriminate alternatives |
| Selection | Product value and agreed support scope | Architectural diversity and value of evidence |
| Implementation | Named supported stack with appropriate evidence | Contract analysis, fixture or experimental prototype may suffice |
| Result | Scoped compatibility and regression evidence | Finding, hypothesis, limitation or feasibility evidence |
| Ownership | Explicit support and maintenance commitments | Investigation owner; no implicit product support |

A validation lab is a possible means of gathering evidence, not an approved procurement list, permanent test farm or new support tier. Select experiments by the assumptions they test, reuse existing fixtures where adequate, and label actual target builds and connected hardware observations separately. Hardware is required only for claims that cannot be established at the selected lower boundary. Positive evidence for one experimental configuration does not establish general conformance. Use the existing RFC/ADR/Spec process for any resulting contract change.

For alternative realizations, observation may be at ordered operations, derived commands, resource retirement, completion/visibility, or an actual presentation boundary. Do not require a framebuffer capture from all endpoints. A deterministic fixture can inject delayed completion, resource invalidation, consumer demand or independent servicing; physical equivalence, device timing and resource behavior require separate evidence. This is not a simulator design (T-30–33, T-35–40, T-42).

## 11. Role coverage and observable outcomes

| Role | Proposed mechanism | Observable result |
| --- | --- | --- |
| GiftUI Maintainer | Focused public integration contracts, bounded support scope, reference suites | Add an external adapter without Core changes and rerun named reference checks. |
| Hobbyist / Experimenter | Ready preset and generic composition path | Start with a desktop screen, replace presentation, retain the same view and state model. |
| Indie Developer — Known Hardware | Board preset, documented overrides, controllable integration tests | Configure input and rerun off-board screen checks; identify verified defaults and overrides. |
| Commercial Application Developer | Pinned inputs, resource/assembly reports, contract versioning and support metadata | Reproduce a release and identify limiting component, constraints and support owner. |
| Hardware Integrator / Platform Porter | External adapters, borrowed resources, explicit lifecycle and failure tests | Replace one component, exercise normal/failed startup and verify safe release after outstanding transfer. |
| Display / Component Vendor | Device/transport separation and focused conformance suite | Demonstrate one device adapter with two injected transports and publish verified combinations. |
| Board / Devkit Vendor | BSP composition and preset variants | Identify verified board revisions, wiring, dependencies and optimized variants. |
| Community Maintainer | Independently versioned distribution, reproducible release checks and ownership metadata | Transfer release authority and demonstrate adoption of successor release by another consumer. |
| QA / Test Infrastructure Author | Controlled time, input, scheduling and completion; recording sinks | Compare state and frames against device observations at equivalent logical points. |
| Product / Solution Integrator | Externally managed shared access, profile comparison and dependency/evidence tracking | Verify shared peripheral arbitration, compare profiles and rerun affected compatibility checks after supplier change. |

Coverage describes a plausible architectural path. It does not claim that the scenarios have been implemented or that all operational ecosystem processes must be automated in the initial delivery.

### 11.1 Role-driven design and traceability matrix

The following expands the role summary into the forty needs discussed during preparation. IDs are local working-paper identifiers, not approved requirements or existing repository IDs. Each row supplies a design question, candidate responsibility and observable evidence. Simulator-related needs are retained as long-term product intent, not current delivery obligations. Resource measurement infrastructure is likewise deferred; existing profile guarantees still apply.

| ID | Role / need | Architectural response to evaluate | Observable evidence / disposition | Decisions |
| --- | --- | --- | --- | --- |
| R01.1 | Maintainer — evolve Core independently | Dependency inversion at existing contract owners | External adapter changes without Core edits | H-01, H-03 |
| R01.2 | Maintainer — bound support | Exact reference configurations and explicit owners | Identify supported combinations without implying universal coverage | H-11 |
| R01.3 | Maintainer — prevent regressions | Shared conformance and reference suites | Rerun portable semantics and target checks after change | H-12, H-14 |
| R01.4 | Maintainer — extend without Core modification | Public focused contracts and products | Independent package implements adapter | H-03 |
| R02.1 | Hobbyist — quick generic bring-up | Platform-level generic factory with defaults | First screen using available display API, no board-specific Host | H-02, H-13 |
| R02.2 | Hobbyist — minimal platform code | Reuse OS/RTOS services, explicit prerequisites | Clean consumer does not copy reference-app wiring | H-01, H-03 |
| R02.3 | Hobbyist — develop without device | Native desktop and controlled test path now; board simulation later | Run portable UI off-board; target simulation deferred | H-12, H-18 |
| R02.4 | Hobbyist — progress toward customization | Configuration-to-composition path | Replace display integration while preserving view/state | H-02, H-11 |
| R03.1 | Indie / known hardware — ready preset | Provider-owned factory with documented defaults | Build a known reference without assembling internal machinery | H-02, H-11 |
| R03.2 | Indie — configure peripherals | Narrow overrides and external hardware definition | Change supported input or display settings and revalidate | H-06, H-11 |
| R03.3 | Indie — verified compatibility | Exact configuration and evidence record | Distinguish verified defaults from unverified overrides | H-09, H-11 |
| R03.4 | Indie — test off-board | Shared test fixtures and portable application tests | Repeat input/time sequence without device; board simulator deferred | H-12, H-18 |
| R04.1 | Commercial — reproducible dependencies | Pinned composition and build inputs | Independent rebuild of identified release | H-11, H-16 |
| R04.2 | Commercial — predictable resources | Preserve profile guarantees; expose limits and unknown costs | Validate configured capacities; comprehensive new cost tooling deferred | H-10 |
| R04.3 | Commercial — diagnostics and tests | Typed failures, observable lifecycle, controlled dependencies | Identify failed constraint and reproduce failure | H-09, H-12 |
| R04.4 | Commercial — support and updates | Versioned contract and evidence scope | Determine impact of dependency change and rerun relevant checks | H-11, H-16 |
| R05.1 | Hardware integrator — public contracts | Minimal public adapter boundary | Integrate outside repository without privileged access | H-03 |
| R05.2 | Hardware integrator — replace components | Focused presentation and service seams | Substitute display or service without new runtime | H-04, H-06, H-07 |
| R05.3 | Hardware integrator — lifecycle/resource access | Owned, borrowed and managed access arrangements | Failed activation and outstanding work preserve external resources | H-08 |
| R05.4 | Hardware integrator — validate and publish | Conformance fixtures and ordinary package distribution | Independent consumer builds and exercises adapter | H-12, H-16 |
| R06.1 | Component vendor — reusable adapter | Device behavior separated from platform binding where useful | Publish adapter independently of full Host | H-06, H-03 |
| R06.2 | Component vendor — board independence | Inject transport with documented constraints | Reuse same adapter across two suitable transports | H-06 |
| R06.3 | Component vendor — demonstrate/test | Recording transport and contract suite | Verify region, encoding, error and completion behavior | H-12 |
| R06.4 | Component vendor — declare compatibility | Contributions and configuration evidence | Consumer identifies compatible combinations and limits | H-09, H-11, H-15 |
| R07.1 | Board vendor — turnkey integration | BSP plus Host Preset | External app starts with vendor defaults | H-02, H-11 |
| R07.2 | Board vendor — hardware defaults | Board definition separate from composition | Identify revision, wiring, owned/borrowed devices | H-06, H-08 |
| R07.3 | Board vendor — generic and optimized variants | Shared contracts, different selected implementations | Switch variants without changing portable UI | H-02, H-04 |
| R07.4 | Board vendor — maintain compatibility | Versioned presets and rerunnable checks | Update dependencies and identify evidence invalidation | H-11, H-16 |
| R08.1 | Community — publish independently | External products/contracts and normal package tooling | Install integration without Core changes | H-03, H-16 |
| R08.2 | Community — reuse integrations | Composable adapters and board definitions | Reuse another provider's component in a new preset | H-02, H-06 |
| R08.3 | Community — explicit ownership | Contract, composition and support owners recorded separately | Locate responsible maintainer for failure | H-11 |
| R08.4 | Community — succession and verification | Reproducible release inputs and transfer of authority | Successor runs checks and independent consumer adopts release | H-16; process automation deferred |
| R09.1 | QA — deterministic execution | Production lifecycle with manual execution binding | Identical script produces equivalent logical observations | H-07, H-12 |
| R09.2 | QA — substitute dependencies | Narrow service and presentation seams | Replace clock, input and target independently | H-06, H-07, H-12 |
| R09.3 | QA — time/input/capture | Scripted opportunities and observation points | Assert state, ordered operations and frame outcomes | H-12 |
| R09.4 | QA — compare hardware and virtual observations | Configuration-labelled evidence | Locate first divergence at equivalent logical boundary; full simulation deferred | H-12, H-18 |
| R10.1 | Product integrator — combine providers | Composition validation independent of provider | Build mixed-provider stack with explicit compatibility | H-02, H-09 |
| R10.2 | Product integrator — shared resources | External arbitration and explicit access lifetime | UI and another peripheral consumer coexist safely | H-08 |
| R10.3 | Product integrator — validate whole assembly | Structural/workload/capability reconciliation | Reject incompatible combination with actionable report | H-09, H-15 |
| R10.4 | Product integrator — maintain across upgrades | Configuration identity and affected-check mapping | Replace supplier or version and rerun applicable evidence | H-11, H-16 |

### 11.2 Cross-role scenarios (candidate design exercises)

Use these as end-to-end stories during RFC review rather than treating each row as a separate subsystem. They intentionally cover first use, customization, operation and maintenance equally; shutdown is one scenario, not the organizing principle.

| Scenario | Roles | Design exercise |
| --- | --- | --- |
| S1 First screen | R01, R02, R03 | Clean external counter: choose native or generic platform path, supply view/state and explicit build inputs, validate, show screen. Count hidden prerequisites qualitatively; no numerical improvement threshold is proposed. |
| S2 Known board to custom board | R02, R03, R07 | Keep the portable screen, move from a preset to a board definition with a different supported display configuration; distinguish parameter override from new composition. |
| S3 Existing firmware | R04, R05, R10 | Reuse a foreign driver and external scheduler; route input, wake, opportunities, errors and completion without changing application ownership. Include failed startup and safe retirement. |
| S4 Reusable component | R05, R06, R07 | Independent display package, two suitable transport bindings, declared constraints, compatible and incompatible assembly cases. |
| S5 Capabilities | R03, R04, R06, R10 | Required feature absent, optional feature absent, and incompatible contributed constraints; expose effective capabilities to application without hardware-specific presentation imports. |
| S6 Resource visibility | R04, R05, R10 | Fixed raster capacity, borrowed shared buffer, unknown foreign allocation; show ownership and available facts without pretending a complete measured budget. |
| S7 Regression and migration | R01, R04, R09 | External counter and Signal Analyzer use common Host contracts; preserve profile semantics and compare controlled input/time/frame evidence across named configurations. |
| S8 Ecosystem maintenance | R01, R06, R07, R08, R10 | Publish a versioned integration, update one dependency, identify affected checks and support scope; reproduce release and exercise successor consumption. |

### 11.3 Role-driven architectural sensitivity review

This review challenges the proposed architecture with alternative representation, presentation and execution constraints. **Retain** identifies robust concepts; **Clarify** identifies a contract question; **Rework if required** identifies a potentially limiting current backend contract for future extensions, not a confirmed implementation defect or initial delivery requirement. The existing forty role requirements are unchanged.

| Role | Retain | Clarify | Rework if required / disposition | Investigation |
| --- | --- | --- | --- | --- |
| R01 Maintainer | Shared Host contracts and bounded support | Separate reference restrictions from invariants | Keep alternative backend restrictions local | H-01, H-04–06 |
| R02 Hobbyist | Generic bring-up and defaults | Diagnose build/representation incompatibility without exposing internal machinery | Avoid forcing a user to reproduce raster machinery for an alternative representation | H-02–04, H-06, H-13 |
| R03 Indie / known hardware | Presets and supported overrides | Distinguish features, pacing and readiness; revalidate overrides | No additional mandatory redesign identified | H-07, H-11, H-15 |
| R04 Commercial | Reproducibility, ownership, bounded support | Resource suitability, guarantee scope and backpressure | Assess stateful presentation/recovery contract gaps | H-05–08, H-10, H-13 |
| R05 Hardware integrator | Foreign bridge and substitutable components | Execution context, build/link and backing lifetime | Assess byte-addressing and payload restrictions | H-03–08, H-13, H-17 |
| R06 Component vendor | Device/transport separation | Distinguish storage, transfer and device update policy | Assess native storage and stateful presentation seams | H-04–06, H-15 |
| R07 Board vendor | Board definition and preset | Build identity, memory properties and provisioning | No additional mandatory redesign identified | H-10–11, H-13 |
| R08 Community maintainer | Independent distribution and reuse | Ensure general Host need not change for a new backend within its contracts | Localize future backend extensions and their versioning | H-03–06, H-16 |
| R09 QA | Controlled time/input and dependency substitution | Observe each relevant handoff and recovery boundary separately | No simulator or new physical equivalence guarantee required | H-07–08, H-12 |
| R10 Product integrator | Shared resources and external execution | Access arbitration, placement and whole-stack validation | Avoid binding common composition to one presentation pipeline | H-04–10, H-15 |

These findings refine the interpretation of R01–R10 and S1–S8 rather than add new supported targets. Review both the role's entry path and its upgrade/maintenance path. A candidate that preserves the initial configurations but needlessly prevents a future external implementation should be revised at the common boundary; a missing future backend implementation alone is not a Host RFC blocker.

### 11.4 Existing-product integration sensitivity review

This second review complements §11.3. It challenges assumptions about ownership and replacement depth, not additional target support. Conditional rework indicates a potential dependency restriction to investigate, not a confirmed defect. The original forty requirements retain their identifiers and scope.

| Role | Retain | Clarify | Conditional rework / disposition |
| --- | --- | --- | --- |
| R01 Maintainer | Common foundation, bounded support | Which reusable layers require runtime-specific inputs? | Localize unnecessary runtime/bootstrap coupling; T-15, T-20–21 |
| R02 Hobbyist | Generic bring-up, presets | Use existing SDK and initialized services with minimal adaptation | Avoid mandatory product reconstruction; T-16, T-23, T-27 |
| R03 Indie / known hardware | Ready configurations | Use vendor startup, explicit defaults and attachment | Revalidate the actual binding; T-16–17, T-24, T-27 |
| R04 Commercial | Reproducibility and ownership | Replacement boundary, comparative evidence, coexistence overhead | Avoid assuming exclusive ownership of the product UI; T-18–19, T-26, T-28–29 |
| R05 Hardware integrator | Foreign bridge and external resources | Existing scheduler, lock/callback contracts, initialized components and external build | Avoid mandatory duplicate scheduler or initialization; T-15–17, T-22–23, T-27 |
| R06 Component vendor | Device/transport independence | Adapt an existing high-level device abstraction; expose only supported features | Preserve semantic and completion obligations; T-23–24 |
| R07 Board vendor | Board definitions and presets | Integrate with existing SDK/startup/build configuration | Avoid requiring replacement of vendor startup; T-15–17, T-27 |
| R08 Community maintainer | Independent packages and maintenance | Replacement boundary, source versions and compatibility scope | Future compatibility packages remain separately maintained; T-25, T-29 |
| R09 QA | Deterministic fixtures and layered evidence | Attachment/retirement, external progress and matched comparative checks | No universal equivalence claim or emulator required; T-19, T-21–22, T-28 |
| R10 Product integrator | External lifecycle and shared access | Distinct initialization, presentation and input authority | Avoid an obligatory product-owned-by-Host model; T-15–19, T-22, T-26–27 |

Use S3, S4, S6–S8 and the additional probes in §14 to examine these concerns together. Independent reuse is not synonymous with arbitrary substitution; unsupported replacement depths may remain explicitly deferred.

### 11.5 Configuration-diversity sensitivity review

This third review examines diverse execution, rendering, presentation and resource models. It refines R01–R10 without adding requirements to the original forty. Retain denotes a useful existing direction; clarify denotes a proposed boundary refinement; conditional rework requires evidence of incompatible contracts or unnecessary common coupling. Previously addressed findings are extended rather than duplicated.

| Role | Retain | Clarify | Conditional rework / disposition |
| --- | --- | --- | --- |
| R01 Maintainer | Common contracts, ordered IR, runtime profiles, bounded reference scope | Separate universal obligations from realization-specific contracts; minimal composition | Avoid obligatory raster types in common Host; T-32, T-35, T-38, T-42–43 |
| R02 Hobbyist | Generic bring-up and existing adapters | Hide scanout, executor scheduling and device servicing behind suitable integration | Do not require users to implement unrelated backend machinery; T-30–31, T-39, T-42 |
| R03 Indie / known hardware | Presets and verified defaults | Buffering, synchronization, fallback and servicing choices belong to verified composition; validate overrides | Expose relevant restrictions without executor-specific UI setup; T-30, T-33–34, T-38–39 |
| R04 Commercial | Explicit ownership, reproducibility and resource visibility | Continuous access, residency, contention, recovery and scope of execution guarantees | Revise frame-completion-based release assumptions if demonstrated; T-30, T-37, T-40–41 |
| R05 Hardware integrator | Foreign drivers, execution binding and external build | Consumer demand, callbacks, cross-executor visibility and resource access | Avoid mandatory push-only execution or CPU-addressable storage; T-31–32, T-35, T-37 |
| R06 Component vendor | Device/transport separation | Vendor may provide a compatible executor or complete semantic endpoint, not only a pixel receiver | Do not universalize pixel-only display contract; T-35–39 |
| R07 Board vendor | Definitions, BSP and presets | Describe resource domains, servicing owners, shared access and minimal composition | Keep specialized mechanisms within integration scope; T-32, T-37, T-39, T-41–42 |
| R08 Community maintainer | Independent packages and bounded support | Conformance by applicable contract family; separate experimental and supported combinations | Avoid closed realization classification in common Host; T-35, T-38, T-43 |
| R09 QA | Controlled fixtures and layered evidence | Delayed execution, ordering, retirement, invalidation, servicing; non-pixel observation | No universal framebuffer capture or simulated hardware equivalence; T-30–33, T-36–40 |
| R10 Product integrator | External composition and shared resources | Arbitration, continuous consumption, independent power and semantic authority | Avoid assuming stopping UI stops all hardware activity or frees all resources; T-30, T-37, T-39–43 |

Review the common extension surface with these roles together. A future realization's absence is not a delivery blocker; an unnecessary common dependency that prevents a justified extension may be a design issue. Preserve accepted semantic and lifetime guarantees, and record unsupported combinations rather than force every provider to implement every model.

### 11.6 Role review of controlled subsystem composition (proposed)

The preferred direction synthesizes the previous three reviews rather than introducing a new hardware requirement or replacing the original forty role requirements.

| Role | Expected benefit | Risk / design check |
| --- | --- | --- |
| R01 GiftUI Maintainer | Common lifecycle and contracts evolve independently of realization internals | Inspect common signatures and imports; avoid both universal raster assumptions and weak semantics. |
| R02 Hobbyist / Experimenter | A ready or generic composition hides specialist graphics machinery | First screen does not require choosing all internal stages or implementing unused services. |
| R03 Indie Developer — Known Hardware | Curated, validated presets and bounded overrides | An override is explicit about whether it changes the verified configuration. |
| R04 Commercial Application Developer | Substitute a compatible subsystem without restructuring the product | Preserve behavioral, resource and authority guarantees; do not imply equivalent performance without evidence. |
| R05 Hardware Integrator / Platform Porter | Implement a specialized pipeline or bind existing facilities | Verify a narrow integration boundary and no mandatory dummy stage; qualify toolchain and lifetime constraints. |
| R06 Display / Component Vendor | Supply a device adapter within a family or an entire conforming realization | Do not require a pixel receiver interface from every provider. Verify conformance at the supplied boundary. |
| R07 Board / Devkit Vendor | Compose existing vendor services and graphics implementations | Avoid duplication of initialization and product-owned resources. |
| R08 Community Maintainer | Maintain specialized families independently | Keep compatibility scope explicit; do not require Core changes for ordinary conforming extensions. |
| R09 QA / Test Infrastructure Author | Test common obligations and family-specific behavior separately | Observe acceptance, retirement and failures without requiring framebuffer capture from every fixture. |
| R10 Product / Solution Integrator | Control subsystem boundaries while delegating internal complexity | Verify composition authority, external scheduling and shared resource access rather than global ownership. |

The most important tension is between R01 and subsystem providers (R05–R08): broad implementation freedom must not introduce incompatible interpretations of the shared contract. R02/R03/R04 additionally test whether the abstraction actually simplifies consumption rather than moving assembly work onto clients.

## 12. Module, package and integration boundaries

Retain existing portable and backend contract owners. Candidate new/generalized module families are:

```text
Portable foundation and runtime       (existing)
Backend foundation                    (existing)
Host composition and lifecycle        (generalize SPEC-015)
Platform service integration          (generalize / define narrow seams)
Reusable raster/storage implementations (audit, reuse or extract)
Concrete platform integrations         (macOS, Linux, Zephyr)
Device and transport adapters          (focused optional integrations)
Presets and reference configurations   (generalize)
Conformance and test infrastructure    (extend existing fixtures)
```

Module ownership, Swift Package boundaries and distribution boundaries are separate decisions.

Source distribution, actual target compilation/linking and integration into a product's build system are also distinct. SwiftPM may distribute components without owning the final firmware build. Qualify reproducible external build inputs and bridge obligations using the named targets; do not require another build-system implementation without demonstrated need. SPEC-002 currently prescribes one Swift package with multiple targets/products, with many integration contracts at `package` visibility. External adapters cannot implement those contracts directly from independent packages merely by adding a dependency. The RFC must identify the minimal public integration surface, its products and compatibility obligations, and coordinate any necessary specification changes. Do not indiscriminately promote all package SPI to public API.

Public integration contracts must be implementable outside the GiftUI repository, independently testable, and compatible with the static build path where promised. Maintain the existing acyclic dependency rules and avoid making concrete platform implementations dependencies of portable or backend foundations.

An existing product should be able to remain the final build and composition root. Evaluate dependency consumption, generated inputs, foreign bridges, startup and linker ownership without requiring the product to adopt a framework-specific executable or build orchestration. For comparative experiments, build-time selection of original versus replacement implementation may suffice; no runtime switch is required. Actual compatibility is constrained by the chosen target/toolchain and contracts. This is a design direction to qualify on the named configurations, not a promise of support for arbitrary build systems (T-27, T-29).

The common composition/lifecycle product should not require every realization-specific dependency. Consider focused optional products for concrete executors, raster implementations and device integrations, with applicable conformance fixtures. The actual module split must follow dependency evidence, not a separate module for each analytical axis. Verify that a minimal reference consumer need not link unrelated backends, input infrastructure, registries or diagnostic tooling; do not infer dead stripping or zero-cost generic specialization without build evidence. A provider may supply a complete conforming endpoint rather than a low-level pixel adapter. These are proposed dependency checks (T-35, T-42–43).

### 12.1 Composition alternatives for RFC review

These alternatives concern assembly mechanisms and are separate from the architecture-shape alternatives in §4.7.4. A typed builder, for example, can assemble specialized subsystems without exposing a flat universal pipeline.

| Candidate | Benefits | Costs / evidence needed |
| --- | --- | --- |
| Minimal extension of current reference Host | Least disruption; preserves known owner boundaries | May retain workload-specific coupling; prove independent consumption and generic bring-up |
| Separate monolithic Host per configuration | Straightforward curated defaults and bounded support | Duplicated lifecycle, combinatorial packages; test replacement and reuse |
| Public fully generic Host | Explicit static dependencies and specialization | Type complexity, compatibility constraints, code duplication; qualify Embedded compiler and ownership |
| Shared typed assembly plus preset factories | Hides composition for ordinary users, permits external composition | Requires carefully chosen public seams and validation; candidate preferred direction, not accepted decision |
| Generated assembly | Can express finite storage and build-time configuration | Generator maintenance and hidden prerequisites; evaluate only for demonstrated need |
| Runtime-erased composition | Convenient dynamic desktop integration | Allocation/dispatch and lifetime implications; not a mandatory Static mechanism |

Separate package products, source-level types and configuration values. Static/Dynamic are runtime profiles, not merely linker modes. Avoid one product per Cartesian combination; avoid mandatory dependencies on every platform. A monorepo with focused products is a viable starting point; external providers may publish their own packages. Traits can be considered for additive optional features, not assumed to enforce exclusive runtime selection. Exact public visibility, conditional build mechanisms and source compatibility need compiler evidence. See §21.6 for the distinction between Host composition, build integration, launch and test configuration, and §22 for a concrete optional-observability mechanism.

## 13. Proposed delivery boundary

The initial architectural delivery should be deliberately bounded, while preserving the broader role-driven vision. This is a proposed scope, not a milestone commitment or approved implementation plan.

- Generalize shared composition, validation and lifecycle for the three named hosts.
- Reuse existing runtime profiles, canonical encodings, raster realizations, display contracts and capability resolution.
- Establish focused platform service seams, minimum external integration API, owned/borrowed access and one externally managed access scenario.
- Demonstrate a real foreign-driver bridge and replaceable display/input integration, preserving pointer admission, presentation provenance and bounded lifecycle semantics (§19).
- Provide minimal preset and reference manifests, pinned inputs, diagnostics and reusable conformance checks.
- Provide controlled off-board integration tests; distinguish physical target validation.

Avoid expanding the supported platform/device matrix beyond what is necessary to demonstrate the architecture. New numerical resource budgets, comprehensive resource accounting instrumentation, and hardware-aware simulation are not prerequisites for the Host architecture. Full ecosystem governance automation is not a prerequisite for the first delivery, but the ownership and reproducibility requirements must be represented in the design.

### Future Work

Additional input directions (see §19.7): non-coordinate input and focus, multiple devices and multi-touch, advanced gestures, accessibility activation and accessibility tooling, hot-plug and recording/replay tooling. Accessibility tooling is explicitly designated Future Work for a later dedicated discovery and design effort; it is not an initial Host RFC deliverable. These do not expand the initial pointer contract.

Hardware-aware Simulator; automated resource optimization recommendations; broad component catalogue; universal BSP/HAL framework; GPU acceleration; additional encodings or raster realizations; alternative stateful presentation and update strategies; language-neutral frontend/IR adapters; universal foreign binary ABI; compatibility facades and GiftUI Try; alternative producer models; generalized mixed-framework presentation and incremental migration tooling; automated differential migration analysis and full comparative resource profiling. These are potential extensions, not requirements for the proposed initial architecture. See §20 for the Simulator Developer sensitivity review; it introduces no supported role or Simulator delivery commitment.

Additional deferred realization investigations: heterogeneous hardware/software execution and synchronization; command-based presentation and device-resident resource management; consumer-driven rendering realizations; alternative work admission bounds; system power-management integration and restoration; shared executor/bandwidth scheduling and detailed contention models; delegation of UI semantics to an external runtime. Investigate only for an authorized concrete need. Preserve the common extension boundaries now; do not select their future APIs or weaken existing contracts. Architecture validation configurations in §10.4 do not change reference delivery or authorize new ports.

General application and graphics resource infrastructure, asset declaration/compilation, multi-package resolution, localization, image resources, dynamic loading/caching and independent asset deployment are Future Work for separate discovery. Section 23 preserves Host integration boundaries only; it does not expand initial delivery. General runtime/platform resource management, automatic allocation and arbitration, new resource-budgeting and monitoring infrastructure and resource-aware simulation are likewise deferred (§24); existing profile, reservation and ledger obligations remain in force.

## 14. Architectural validation scenarios

| Scenario | Required evidence |
| --- | --- |
| Same portable application on three hosts | Same views and state semantics, equivalent normalized operation meaning; target-specific pixel encoding differences explicitly handled |
| Display replacement | Same runtime and application, new display integration passes stack validation |
| Device adapter reused | Same adapter with two transport implementations, normal and failure checks |
| Existing C driver | Successful compile/link and operation, correct error and lifetime mapping |
| Borrowed peripheral with transfer outstanding | Stop/drain or safe cancellation before releasing access; external owner remains valid |
| Shared peripheral | Demonstrate arbitration and bounded failure behavior with another consumer |
| Incompatible configuration | Precise deterministic startup rejection, no unintended live-owner activation |
| Controlled off-board interaction | Repeatable time/input/opportunity/completion sequence and recorded state/frames |
| External adapter | Build from an independent package without modifying Core |
| Reference release reproduction | Rebuild pinned inputs, record exact tooling and evidence scope |
| Component replacement | Determine affected checks, revalidate, preserve ownership and contract compatibility |

Additional candidate contract probes for RFC design (not new product acceptance criteria):

| Probe | Expected architectural evidence |
| --- | --- |
| Alternative endpoint shape | Identify whether common Host depends on concrete raster descriptors or only the required semantic endpoint |
| Delayed presentation | Distinguish admitted facts, dirty intent, acceptance, release, transfer and readiness without replaying producers or discarding admitted actions |
| Storage suitability | Explain why a resource may be unsuitable despite sufficient aggregate capacity; identify the relevant property or owner |
| Partial transfer or uncertain device state | Preserve correct failure containment and resource lifetime; do not claim physical output is known without evidence |
| Independent build integration | Identify source/compile/link/runtime evidence and target-specific prerequisites separately |

Additional existing-product integration probes (candidate design evidence, not added product acceptance criteria):

| Probe | Expected architectural evidence |
| --- | --- |
| Existing initialized environment | Attach to externally initialized display/services; failure and retirement preserve unrelated external state and ownership |
| Partial subsystem adoption | Product retains navigation and scheduling; explicit presentation/input authority and outstanding work remain coherent at session boundaries |
| Alternative producer | Identify reusable lower layers and test or reason about one-shot semantics; document unsupported producer shapes without changing current contracts |
| External product build | Identify startup, linker, generated inputs and source/link boundaries; qualify a supported path without taking ownership of final executable |
| Replacement comparison | Identify matched control, retained/replaced responsibilities, comparable observations and explicitly unsupported or unknown behavior |

The first two inform current Host boundaries; the remaining probes may be investigations or future work depending on the RFC scope. They do not require a compatibility frontend or mixed-framework implementation.

Additional configuration-diversity probes (design exercises, not added product acceptance criteria):

| Probe | Expected architectural evidence | Findings |
| --- | --- | --- |
| Continuous consumer and replacement | Accepted frame or completed transfer does not release still-consumed storage; replacement/retirement is observable; externally retained output has a valid owner | T-30 |
| Consumer demand without new UI work | Prepared owned data is serviced in the permitted context without re-invoking the producer or retaining its borrowed stream | T-31 |
| Dependent operations on different executors | Preserve painter order, visibility and failure containment despite asynchronous completion; distinguish supported equivalent fallback from unsupported or approximate behavior | T-32–34 |
| Non-raster endpoint shape | Identify whether common Host requires raster descriptors, storage or pixel payload; an analytical or recording endpoint suffices for the dependency probe | T-35–36 |
| Device resource invalidation | Separate local handle lifetime from device residency; dependent work and recovery are handled before reuse | T-37 |
| Bounded alternative admission | Account for expansion, queue/staging capacity and reservation before irreversible effects; preserve one-shot and failure rules | T-38 |
| Idle UI with device service obligation | Identify independent servicing owner and progress while no frame is dirty; distinguish UI state, retained output and power state | T-39–40 |
| Shared executor access | Identify contention and access authority without assuming exclusive capacity or a guaranteed latency | T-41 |
| Minimal composition | Identify optional dependencies absent from a constrained build while maintaining applicable contracts; actual linked evidence only when a build is performed | T-42 |
| Semantic delegation boundary | Determine whether an external implementation merely realizes output or independently owns UI actions/layout/state; route the latter to separate design | T-43 |

The probes may be analyzed using abstract fixtures before new hardware or realizations exist. The evidence should state the hypothesis, configuration, observed boundary, outcome and limitations. Where an existing scenario already provides equivalent evidence, reuse it rather than create a duplicate mandatory test.

Use existing fixtures or contract analysis first. New backend implementations are not prerequisites for these design reviews.

These scenarios should inform acceptance criteria; the RFC must decide which are required for the initial reference delivery and which establish longer-term role coverage.

### 14.1 Controlled-composability boundary probes

Use four bounded design compositions to compare the preferred architecture against the fixed-pipeline and arbitrary-graph alternatives. They are analytical or fixture-based probes, not additional reference hosts, product acceptance criteria or commitments to new hardware.

| Probe | Hypothesis | Evidence / negative signal |
| --- | --- | --- |
| A — Existing software raster subsystem | The common contract preserves the existing foundation | Map actual owner contracts and reference path; negative signal: unnecessary adapter copies, new storage, lost semantics or broad raster rewrite. |
| B — Command-only subsystem shape | Common Host does not require local pixel storage | Inspect signatures/imports and, where justified, a bounded recording endpoint; negative signal: mandatory raster descriptors, fake buffers or special cases in common Host. No real command backend required. |
| C — Externally managed subsystem | Existing product retains composition, startup, scheduler and resource authority | Map attachment, execution and retirement; negative signal: compulsory new scheduler or initialization/teardown of borrowed infrastructure. |
| D — Minimal conforming subsystem | Obligations can be satisfied without unrelated machinery | Inspect dependency closure, optional input/services and metadata placement; qualify linked footprint on a supported toolchain if a build is undertaken. Negative signal: mandatory unused facilities. |

For each probe distinguish design reasoning, source inspection, compiler evidence, fixture results and physical evidence. A successful mock does not establish actual hardware feasibility. Reuse the §14 and role-matrix scenarios rather than create duplicate delivery tests. Compare both common-boundary complexity and the cost transferred to subsystem authors.

## 15. Open decisions and investigation backlog for the RFC

| ID | Decision / investigation | Evidence or question to resolve |
| --- | --- | --- |
| H-01 | Host boundary | Identify generic versus Signal Analyzer-specific SPEC-015 roles and lifecycle steps; preserve typed admission/model/action binding semantics. |
| H-02 | Composition representation | Compare typed generics, builders and generated composition on macOS, Linux and Embedded Swift; check code size, ownership and failure paths. |
| H-03 | Public integration surface | Inventory exact package SPI consumed by external adapters; define minimal stable contracts and product/package changes. |
| H-04 | Backend reuse | Inspect current Swift source and tests for actual duplication across full-surface and tiled paths; extract only justified common code. |
| H-05 | Surface responsibility | Evaluate whether storage and presentation-responsibility tracking should remain coupled; prove equivalent failure and transfer semantics. |
| H-06 | Display/transport contracts | Verify existing DisplayTarget suffices for selected native, framebuffer and borrowed-driver paths; specify any narrow missing device/transport seam. |
| H-07 | Platform services | Define clock/scheduling/wake/input/execution boundaries and supported execution modes without duplicating SPEC-009 state. |
| H-08 | Ownership and completion | Define owned, borrowed and managed shared access; prove partial activation, outstanding transfer and teardown ordering. |
| H-09 | Validation and diagnostics | Generalize ordered startup gates without weakening existing detection precedence; retain authoritative health and original failures. |
| H-10 | Resource accounting | Determine static/build-time versus runtime descriptors and how actual linked/peak evidence is produced for each stack. |
| H-11 | Presets and support | Define override semantics, exact reference identity, pinned dependencies, verification scope and support responsibility. |
| H-12 | Test infrastructure | Define common fixtures, logical observation points, connected/off-board separation and rerun strategy. |
| H-13 | Platform feasibility | Qualify AppKit integration, Linux framebuffer and input path, Zephyr toolchain/bridge, target timing and resource limits. |
| H-14 | Migration | Map proposed changes to current SPEC owners, preserve reference behavior, identify required coordinated ADR/spec amendments. |

Recommended RFC preparation sequence: first audit implementation and contract visibility; then resolve component boundaries, composition and ownership; then specify target compositions and validation/lifecycle behavior; finally establish distribution, evidence and acceptance criteria. The RFC should explicitly compare alternatives, including retaining the existing reference-host model with minimal extensions, and record trade-offs rather than treating this working paper as an accepted solution.

### 15.1 Additional decisions from role review

| ID | Decision / investigation | Evidence or question to resolve |
| --- | --- | --- |
| H-15 | Application-facing capabilities | Determine mandatory/optional declarations and effective snapshot exposure using existing capability owner; distinguish absent feature, invalid stack and operational failure. |
| H-16 | Independent integration lifecycle | Determine minimum reproducible package metadata, compatibility/support distinctions, update checks and ownership succession without a mandatory registry. |
| H-17 | Foreign integration boundary | Qualify real C/C++ bridge and externally driven firmware; decide supported source-level interfaces before promising binary ABI. |
| H-18 | Simulator extensibility (future work) | Preserve substitutable external dependencies and configuration identity now. Simulator requirements, fidelity, hardware models and UI tooling need their own proposal/design. |

### 15.2 From working paper to RFC, ADR and Spec

The following are candidate decision clusters, not a mandated one-RFC-per-row split. Start with a coherent Host integration RFC that can explain the complete architecture across all roles; extract separately reviewable decisions where their contracts and evidence can stand alone. Avoid circular draft dependencies. Existing contract owners retain semantic authority until amendments are approved.

| Cluster                                  | Decisions           | Candidate specification outputs                                                                    | Review evidence                                                  |
| ---------------------------------------- | ------------------- | -------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| A — Assembly and public extension        | H-01–04, H-06, H-17 | Component responsibilities, external products/contracts, composition paths, bridge obligations     | S1–S4; actual external build on supported toolchains             |
| B — Execution and resource ownership     | H-05, H-07–08       | Lifecycle states, serialization, admission/wake, activation rollback, frame handoff and completion | S3, S7; preserve SPEC-009/014/015 semantics                      |
| C — Compatibility and capabilities       | H-09, H-15          | Validation ordering, contributions, effective snapshot, optional absence, diagnostics              | S5; positive and negative configurations                         |
| D — Resource visibility                  | H-10                | Ownership and capacity facts, unknown reporting; later accounting contract                         | S6; no new numeric approval threshold                            |
| E — Reference compositions and migration | H-11, H-13–14       | Named host compositions, preset overrides, clean consumer setup, reference-app migration           | S1–S3, S7; actual target builds and scoped hardware checks       |
| F — Testability and conformance          | H-12                | Controllable service bindings, fixture contracts, observation points and evidence scope            | S3–S7; deterministic off-board checks, separate connected checks |
| G — Independent maintenance              | H-16                | Configuration identity, compatibility evidence, release ownership and upgrade expectations         | S8; independent consumer and reproducible checks                 |

The resource integration findings in §23.9 refine existing clusters A–G without introducing a resource-subsystem RFC or mandatory resource tooling. H-18 is future work, not a required decision cluster for the initial RFC. The external tooling findings in §21.9 refine existing clusters, especially A, B, E and F, without adding a mandatory tooling deliverable. C and D must be considered early enough that composition does not hide capabilities or resource ownership; full cost-model tooling may be designed independently. F informs A/B from the start rather than being added after implementation. E tests the architecture against all named targets instead of letting desktop convenience define the embedded contract.

For each RFC, record scope and adjacent owners, selected role IDs and cross-role scenarios, current contract evidence, candidate alternatives, proposed changes, compatibility effects, risks and unresolved questions. After review, extract significant accepted choices into ADRs. Specs should define normative interfaces, inputs, outputs, state transitions, failure precedence, lifetime obligations and observable tests; avoid using illustrative Swift sketches as normative signatures. Maintain a trace from role need → scenario → decision → Spec clause → evidence, with explicit covered/deferred/blocked dispositions. A deferred requirement is not a passed check.

### 15.3 Evidence gaps and scope reconciliation

This revision incorporates discussion-derived proposals, not a new repository audit. Before publication of an RFC, refresh the pinned source and current accepted Proposal, inspect actual visibility and implementation sharing, and map changes to applicable accepted ADRs/Specs. The earlier Proposal text available during discussion included numerical consumer ceilings and reference-specific conditions; reconcile any conflicting accepted requirements through the proper amendment process rather than silently removing them. The exact latest Proposal/RFC revisions have not been independently verified here.

Open blockers include the actual minimum Static application binding/storage API, legal public exposure of existing scoped storage, platform-specific execution binding, foreign compiler/link feasibility, and whether existing validation and capability vocabulary can express the proposed configurations. There are no new measurements, successful builds, hardware tests or accepted decisions in this revision. Keep open questions open until the relevant evidence or maintainer decision exists.

### 15.4 Cross-cutting findings and RFC disposition

The following trace supplements H-01–H-18 without multiplying RFCs or changing the role requirement identifiers. Priority refers to resolving or explicitly bounding the architectural question, not implementing new functionality.

| ID   | Finding / question                                                            | Existing decisions     | Priority | Proposed disposition                                                                 |
| ---- | ----------------------------------------------------------------------------- | ---------------------- | -------- | ------------------------------------------------------------------------------------ |
| T-01 | General Host independence from concrete raster pipeline                       | H-01–04                | High     | Inspect dependency boundary; retain existing endpoint where sufficient               |
| T-02 | Logical color, encoding, storage and payload are distinct                     | H-04, H-06             | High     | Scope current byte-oriented representations; future encoding changes separate        |
| T-03 | Raster realization, storage, transfer and physical presentation are distinct  | H-04–06                | High     | Review coupling; retain reference realizations                                       |
| T-04 | Acceptance, release, transfer, physical completion and readiness are distinct | H-05, H-07–08          | High     | Map existing facts and lifetime guarantees; clarify only required gaps               |
| T-05 | Application progress and presentation pacing                                  | H-07–08, H-15          | High     | Review admission, coalescing, backpressure and retry rules                           |
| T-06 | Stateful presentation and recovery                                            | H-05–06, H-10          | Medium   | Identify owner and extension limits; new strategies future work                      |
| T-07 | Logical damage versus processing/transfer/update regions                      | H-04, H-06, H-15       | Medium   | Preserve clipping and unchanged content; alternative strategies future work          |
| T-08 | Capability, constraint, policy and operational health                         | H-09, H-15             | High     | Retain resolver authority; distinguish categories                                    |
| T-09 | Resource capacity, suitability, placement and access                          | H-08–10                | High     | Identify essential facts and ownership now; detailed accounting later                |
| T-10 | Scope and phase of resource guarantees                                        | H-08, H-10, H-13       | High     | Review existing Static contract; no implicit waiver                                  |
| T-11 | Execution binding independent of threading/OS model                           | H-07–08                | High     | Specify semantic guarantees and supported contexts                                   |
| T-12 | Distribution, compilation/linking and firmware integration                    | H-03, H-13, H-17       | High     | Verify actual reference build paths                                                  |
| T-13 | Layered observation and evidence boundaries                                   | H-12                   | Medium   | Extend existing fixtures as needed; simulator remains future work                    |
| T-14 | Configuration identity includes target and build inputs                       | H-11, H-13, H-16       | Medium   | Record reproducible compatibility evidence                                           |
| T-15 | Host versus external product composition root                                 | H-01–03, H-17          | High     | Clarify assembly authority and session boundary                                      |
| T-16 | Construction, provisioning, initialization and attachment                     | H-02, H-08             | High     | Map pre-existing dependencies and rollback obligations                               |
| T-17 | Resource ownership versus lifecycle authority                                 | H-08                   | High     | Define permitted effects and retirement                                              |
| T-18 | No necessary ownership of entire product UI                                   | H-01, H-07–08          | High     | Bound the subsystem contract; mixed UI future work                                   |
| T-19 | Resource access, presentation authority and input routing                     | H-06–08                | High     | Clarify coordination and pending work at session boundary                            |
| T-20 | Reusable presentation infrastructure and runtime independence                 | H-01, H-03–04, H-17    | High     | Audit dependency boundary; conditional rework only with demonstrated need            |
| T-21 | Alternative producers versus one-shot contract                                | H-04–06, H-17          | Medium   | Preserve current semantics; alternative models future work                           |
| T-22 | External execution contexts, locks and callback progress                      | H-07–08, H-17          | High     | Specify supported blocking and progress obligations                                  |
| T-23 | Reuse at different existing integration boundaries                            | H-03, H-06–07, H-17    | High     | Prefer compatible existing abstractions and services                                 |
| T-24 | Original, adapted and effective capabilities                                  | H-09, H-15             | High     | Resolve only supported contributions                                                 |
| T-25 | Compatibility coverage versus capabilities                                    | H-09, H-14–15          | Medium   | Keep migration coverage separate; tooling future work                                |
| T-26 | Integration, coexistence and whole-product resource scope                     | H-08, H-10             | Medium   | Record attribution boundaries; measurements deferred                                 |
| T-27 | External composition/build root and final executable                          | H-02–03, H-13, H-17    | High     | Qualify supported dependency build route                                             |
| T-28 | Matched comparison of original and replacement                                | H-12, H-14             | Medium   | Bound evidence; automated differential tooling future work                           |
| T-29 | Explicit replacement boundary and support scope                               | H-11, H-14, H-16–17    | Medium   | Describe retained/adapted/replaced responsibilities                                  |
| T-30 | Continuous resource consumption beyond frame completion                       | H-05–06, H-08, H-10    | High     | Clarify retirement and access lifetime; continuous realization itself not required   |
| T-31 | Producer-driven versus consumer-driven progress                               | H-04, H-06–08          | High     | Investigate demand boundary; preserve one-shot semantics; new realization deferred   |
| T-32 | Heterogeneous execution and visibility/order                                  | H-04–05, H-08, H-15    | Medium   | Scope current synchronous raster implementation; alternative execution separate      |
| T-33 | Explicit fallback admissibility                                               | H-04, H-09–10, H-15    | Medium   | Preserve semantic and resource compatibility; no implicit fallback                   |
| T-34 | Application capabilities versus executor features                             | H-09, H-15             | High     | Keep effective behavior, executor selection and health distinct                      |
| T-35 | Backend-specific realization contracts                                        | H-01, H-03–06, H-17    | High     | Audit common dependency boundary; no universal pixel path                            |
| T-36 | Backend-owned derived representation lifetime                                 | H-04–06, H-08          | Medium   | Investigate existing permission and lifetime limits; no borrowed IR retention/replay |
| T-37 | Device-resident resources and validity                                        | H-06, H-08–10          | High     | Avoid mandatory CPU-addressable storage; residency management deferred               |
| T-38 | Backend-specific work admission and capacity                                  | H-04–06, H-09–10       | Medium   | Examine reservation facts; keep existing failure semantics                           |
| T-39 | Independent device servicing obligations                                      | H-07–08, H-10          | High     | Identify owner and progress conditions; no mandatory Host task                       |
| T-40 | Independent power/presentation lifecycles                                     | H-07–08, H-10          | Medium   | Preserve distinct states; full power management deferred                             |
| T-41 | Shared execution capacity and contention                                      | H-08–10                | Medium   | Clarify access versus service guarantees; scheduling/modeling deferred               |
| T-42 | Minimal conforming composition                                                | H-01–03, H-09–10, H-13 | High     | Check optional dependency and runtime machinery boundaries; retain Static guarantees |
| T-43 | Semantic delegation boundary                                                  | H-01, H-04, H-17       | High     | Preserve semantic authority; distributed UI semantics separate                       |

**Review classification:** retain the Host/preset/ownership/portable-operation model; clarify execution, resource, capability, build and observation contracts; investigate conditional rework of representation and presentation contracts only when a concrete future integration cannot meet them. For initial delivery, a blocker is a demonstrated inability to meet an accepted requirement or a common-boundary decision that would unnecessarily prevent extension, not the absence of a hypothetical device implementation. No new supported hardware, numeric budget, simulator commitment, accepted ADR or implementation evidence follows from this review.

The sensitivity review is based on architecture reasoning and the existing documented baseline. Actual feasibility and any proposed changes to established SPEC owners require fresh source inspection and appropriate review. A dedicated follow-up may address alternative presentation mechanisms, storage representations or cost models once there is an authorized concrete need.

The subsequent application-integration review extends this register with T-44–T-56 in §18.9; use both registers together.

### 15.5 Existing-product integration decision routing

T-15–T-29 refine existing H-01–H-18 rather than introduce independent mandatory decisions. Cluster A addresses external composition and dependency seams (T-15, T-20–23); B addresses attachment and authority (T-16–19, T-22); C distinguishes adapter contributions and migration coverage (T-24–25); D records resource attribution boundaries (T-26); E qualifies external build and replacement identity (T-27, T-29); F scopes matched observations (T-28); G records compatibility and support scope (T-29). Cross-cluster references are intentional; allocate each final contract to its semantic owner. Resolve common-boundary blockers for the accepted scope; defer alternative producer designs and compatibility frontends unless independently authorized.

This review is a conceptual stress test based on discussion, not new source inspection, compilation, hardware testing or an accepted change to specifications. The named reference targets, current producer semantics, Static guarantees and initial delivery boundary remain unchanged. No additional hardware support is implied.

### 15.6 Configuration-diversity decision routing

T-30–T-43 extend the existing findings rather than introduce fourteen new RFCs. Classification for review:

- **Common-boundary guardrails:** T-30, T-34–35, T-37, T-39, T-42–43. Consider these during initial Host design so the common interface does not impose unnecessary representation, progress or dependency constraints.
- **Contract investigations:** T-31–33, T-36, T-38. Inspect the actual endpoint and producer contracts, synchronization and admission guarantees. Conditional rework is warranted only by a demonstrated conflict with an accepted scope or an authorized extension, not by hypothetical hardware alone.
- **Future-design sensitivity:** T-40–41. Account for authority and access boundaries now; do not design full power management, resource scheduling or detailed models in this RFC.

| Cluster | Additional focus / candidate Spec questions |
| --- | --- |
| A | T-35, T-42–43: public dependency surface, applicable endpoint obligations, minimal conforming composition and semantic authority. |
| B | T-30–32, T-36–40: access lifetime, retirement, visibility, demand and progress ownership; distinguish UI from device lifecycle. |
| C | T-33–35, T-38: effective behavior, realization compatibility, fallback and admission evidence. |
| D | T-30, T-37–38, T-41–42: resource domains, residency, capacity and contention; no new quantitative approval threshold. |
| E | T-35, T-42: retain the named reference configurations; qualify minimal/external builds, not new experimental targets. |
| F | T-30–33, T-36–40, T-42: observation boundaries, delayed/independent work and conformance fixtures; physical claims require scoped evidence. |
| G | T-35, T-43: provider-specific conformance and explicit support scope; distinguish experimental validation from maintained reference delivery. |

Use §10.4 and §14 to select the least costly discriminating evidence for each open question. For example, a common dependency restriction can be investigated by inspecting public signatures and attempting a bounded fixture; a claim about actual device resource retirement requires evidence at that consumer's boundary. No new build or physical result has been produced in this revision. The third review is based on the architecture discussion of diverse configuration classes, not a new audit of GiftUI or a supported hardware list. All changes are proposed or investigative; the current target, producer, runtime and raster contracts remain authoritative.

### 15.7 Synthesis: Host abstraction and controlled composability

This is the preferred organizing direction for subsequent RFC design, as agreed in the architecture discussion. It synthesizes T-01–T-43; it does not create an additional independent triage finding or supersede an accepted specification. The actual common semantic contract is the central open architectural question.

| Existing decision area | Review question and expected output |
| --- | --- |
| A / H-01–04, H-06, H-17 | Identify the smallest reusable subsystem boundary and its public dependency surface; compare fixed pipeline, arbitrary graph and specialized subsystem alternatives. Show which existing types remain family-specific. Select a composition mechanism only with actual source/compile evidence. |
| B / H-05, H-07–08 | Allocate admission, progress, completion, authority and retirement obligations without moving runtime or backend internals into Host. Clarify what the Host coordinates versus what owners execute. |
| C / H-09, H-15 | Define effective behavior, admissibility and error reporting at the common boundary; keep executor selection and internal fallback local. |
| D / H-10 | Preserve scoped resource suitability and lifetime facts; do not require universal runtime accounting or new numerical budgets. |
| E / H-11, H-13–14 | Demonstrate the direction through existing reference paths and migration; retain current supported scope. |
| F / H-12 | Separate common conformance and family-specific fixtures; use §14.1 probes to detect over-abstraction and hidden coupling. |
| G / H-16 | Define provider responsibility, independently maintained compositions and verified support envelopes; avoid universal compatibility promises. |

Candidate RFC/ADR outcomes are a bounded common Host contract, hierarchical assembly/extension policy, and an explicit allocation of shared versus family-specific responsibilities. Candidate Spec outputs include applicable obligations and observables for admission, lifecycle, failure, capabilities, execution and resource retirement, plus conformance and negative-composition tests. Decide which choices form one coherent review cluster rather than mandate one ADR or Spec per row. Exact signatures, module/package splits and future realization designs remain open.

Start with the existing owner and dependency audit, map the preferred boundary to the current raster path, then challenge it with the four probes. Review the role outcomes and compare the cost of abstraction to the simpler alternative before accepting the boundary. Resolve actual blockers for accepted scope; defer mechanisms without a concrete authorized need. Simulator, GiftUI Try, full resource-accounting infrastructure and new backend implementations remain Future Work. No new source audit, build, measurement or hardware test is established by this synthesis.

The feasibility review in §17 provides candidate migration dispositions, blockers B1–B5 and qualitative gates AG-01–AG-08 for these same decision clusters.

For the separately scoped Backend architecture workstream, apply the ownership and decision routing in §§25.7–25.9 to the existing H/T registers and clusters A–G. Shared contract changes require coordinated review; local graphics design should not become a common Host responsibility.

## 16. Source references

The first group of links refers to the original pinned specification baseline used in this paper. A supplementary group records the later input review baseline.

- [README](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/README.md)
- [spec-001-signal-analyzer-reference-application](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-001-signal-analyzer-reference-application.md)
- [spec-002-portable-foundation](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-002-portable-foundation.md)
- [spec-003-failure-outcomes-and-containment](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-003-failure-outcomes-and-containment.md)
- [spec-004-capability-contribution-and-resolution](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-004-capability-contribution-and-resolution.md)
- [spec-005-text-resources](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-005-text-resources.md)
- [spec-008-rendering](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-008-rendering.md)
- [spec-009-execution-cycle-and-frame-handoff](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-009-execution-cycle-and-frame-handoff.md)
- [spec-010-observable-reference-state](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-010-observable-reference-state.md)
- [spec-011-interaction](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-011-interaction.md)
- [spec-012-canvas-path-stroke-drawing](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-012-canvas-path-stroke-drawing.md)
- [spec-013-runtime-profiles](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-013-runtime-profiles.md)
- [spec-014-backend-integration](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-014-backend-integration.md)
- [spec-015-host-configuration](https://github.com/level-two/GiftUI/blob/fca67ce0f8b39ff5f485755bd975dec33d1d773d/docs/specs/spec-015-host-configuration.md)

The role matrix, cross-role scenarios, additional decision clusters, three sensitivity reviews and scope refinements are derived from the Host architecture discussion, including conceptual alternative-realization and integration scenarios, not from new source inspection. The third review does not independently establish manufacturer-specific behavior or toolchain feasibility.

The primary reviewed foundation is SPEC-002/003/004/005/008/009/012/013/014/015. SPEC-001/010/011 are related reference and integration contracts; their full independent audit is not claimed here.

### Supplementary input review sources (2026-11-26)

The `main` tree returned by repository inspection was `05910a57d80783edddda6db805894a61de58697f`. Files were read from `main`; the links below are branch links, not immutable commit references.

- [spec-002-portable-foundation.md](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-002-portable-foundation.md)
- [spec-009-execution-cycle-and-frame-handoff.md](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-009-execution-cycle-and-frame-handoff.md)
- [spec-011-interaction.md](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-011-interaction.md)
- [spec-015-host-configuration.md](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-015-host-configuration.md)
- [HostNormalizedInputGate.swift](https://github.com/level-two/GiftUI/blob/main/Sources/GiftUIHostConfiguration/HostNormalizedInputGate.swift)
- [PiScreenInputEventDecoder.swift](https://github.com/level-two/GiftUI/blob/main/Sources/GiftUIPlatformRaspberryPi/PiScreenInputEventDecoder.swift)
- [LinuxSignalAnalyzerPiInputPump.swift](https://github.com/level-two/GiftUI/blob/main/Sources/SignalAnalyzerRaspberryPiARMv6/LinuxSignalAnalyzerPiInputPump.swift)
- [DynamicSignalAnalyzerPiInputCoordinator.swift](https://github.com/level-two/GiftUI/blob/main/Sources/SignalAnalyzerTargetHost/DynamicSignalAnalyzerPiInputCoordinator.swift)
- [StaticSignalAnalyzerNRFInputABI.swift](https://github.com/level-two/GiftUI/blob/main/Sources/SignalAnalyzerTargetHost/StaticSignalAnalyzerNRFInputABI.swift)

## 17. Architecture feasibility, foundation reuse and evolutionary migration

**Status:** discovery assessment of the preferred direction in §4.7, not an approved design or implementation plan. This review reuses the pinned specification audit in §3 and the target selections in §7. It does not refresh repository evidence, establish current source dependencies, prove compiler feasibility or estimate implementation effort. Three Host families imply four reference configurations (macOS Dynamic and Static, Linux Dynamic and Zephyr Static).

### 17.1 Feasibility hypothesis and migration boundary

The preferred architecture extends the existing separation of semantic production and presentation to Host composition. The working hypothesis is that the existing raster stack can be retained as the first specialized graphics subsystem, while application-specific composition and unnecessary common dependencies are removed. No architectural need for a second runtime, new render IR, parallel lifecycle engine, universal render graph or replacement rasterizer has been identified for the nearest targets. This is not proof that the migration is small: actual dependency directions, public access, storage binding and integration costs remain open.

| Existing owner | Proposed disposition | Migration implication / evidence needed |
| --- | --- | --- |
| `GiftUI` | Preserve | Keep portable declarations and values; check consumer-facing distribution. |
| `GiftUIRenderCore` | Preserve | Retain operation semantics, ordered sinks and borrow rules. |
| `GiftUIRenderLowering` | Preserve | Retain shared lowering, preflight and workspace semantics. |
| `GiftUIExecution` | Preserve / verify | Qualify the frame endpoint and execution seams without creating duplicate execution state. |
| `GiftUITextResources` | Preserve | Keep exact identities, metrics and raster-view obligations; do not implicitly relax text equivalence. |
| `GiftUISurfaceCore` | Encapsulate | Keep the existing surface and encoding contracts inside the raster family. |
| `GiftUIRasterCore` | Encapsulate | Preserve limits, canonical realization and golden fixtures; inspect actual algorithm sharing. |
| `GiftUIDisplayCore` | Encapsulate | Preserve reservation, transfer, payload and health contracts for raster presentation. |
| `GiftUIBackendIntegration` | Encapsulate | Reuse the existing assembled raster endpoint; do not mandate an additional wrapper or universalize its internal dependencies. |
| `GiftUICapabilities` | Preserve / investigate extension | Keep pure typed resolution and snapshot ownership; qualify separation of raster-specific vocabulary and application-facing results. |
| `GiftUIFailureCore` | Preserve | Keep failure meanings and containment. |
| `GiftUIFailureExecution` | Preserve | Keep execution correlation at its existing semantic owner. |
| `GiftUIRuntimeCore` | Preserve / verify | Retain common coordinator, validate independence from concrete host bindings. |
| `GiftUIRuntimeDynamic` | Preserve | Retain profile-specific storage and behavior. |
| `GiftUIRuntimeStatic` | Preserve / verify | Qualify external finite storage provisioning and zero-heap guarantees with actual target builds. |
| `GiftUIHostConfiguration` | Generalize | Separate reusable validation and lifecycle support from reference workload and application-specific bindings. |
| Platform and application adapters (not a proposed new module list) | Extend where necessary | Expose minimal supported bindings, presets and external build paths. |

Preserve means preserve semantic authority, not promise unchanged source files. Encapsulate means restrict the scope of existing specialized contracts, not merge targets or hide legitimate family-specific extension APIs. Generalize or extend only when evidence shows a needed boundary is unavailable.

### 17.2 Existing handoff as the common-boundary candidate

`SynchronousFrameEndpoint` (SPEC-009; §3.2) is the first candidate for the common work handoff. `RasterBackendEndpoint` already realizes this boundary under SPEC-014. Inspect actual imports, public signatures, generic constraints and transitive dependencies before introducing another abstraction. The intended dependency shape is:

```text
UI execution -- normalized one-shot offer --> semantic endpoint
                                                  |
                                    specialized implementation
                                    (existing raster stack first)
Host -- coordination of session and execution obligations --> applicable owners
```

A frame endpoint is not automatically a full subsystem lifecycle interface. If necessary, identify separate, narrow session/progress bindings rather than turn the endpoint into an omnibus protocol. Preserve the synchronous one-shot producer, borrow lifetimes, ordering, pre-/post-transfer distinction, no replay of admitted facts, authoritative health and failure containment. Backend-owned derived representations must remain subject to applicable contracts. A future non-raster realization is not a reason to change these guarantees now.

A common-boundary probe may use a non-raster recording endpoint to expose dependency assumptions. Passing such a probe does not prove real alternative rendering, physical equivalence, asynchronous hardware correctness or new platform support. Avoid fictitious surfaces, payload writers or raster capability contributions merely to satisfy common Host signatures.

### 17.3 Reclassify SPEC-015 composition responsibilities

The current eighteen roles in §3.8 combine general integration obligations with Signal Analyzer-specific assembly. The following is a candidate allocation of responsibilities, not a new required graph schema. Reuse `HostComponentGraphView`, reports and validators where their semantics remain suitable; isolate reference-specific checks rather than discard the entire foundation.

| Existing responsibility | Candidate owner / location |
| --- | --- |
| Runtime profile | UI execution composition |
| Text resources | Shared resource contracts; runtime and graphics consumers according to their obligations |
| Four `rasterPresentation` contributions | Existing resolver and raster-family composition; producer and Host policy retain their actual contribution authority |
| Effective application-facing capabilities | Host composition exposes results through existing capability owner; not a second independent resolver by default |
| Endpoint | Graphics subsystem |
| Application executor | Execution binding / application integration |
| Signal source, repository, use cases | Client application / reference workload |
| Fact admission | Existing execution and application binding owners |
| Action domain and handler | Application and runtime binding |
| Root model target | Runtime/application binding |
| Normalized input | Input integration, using established vocabulary and admission rules |
| Wake requester | Execution binding |
| Residual policy | Applicable semantic owner, coordinated by Host |

Retain pure bounded validation and prescribed detection precedence before activation of new live owners. Already initialized external resources are attached according to granted authority, not initialized or destroyed again. Preserve typed failures, serialized opportunities, input eligibility, wake coalescing versus admitted facts, residual handling and ordered teardown. Current terminal shutdown requires a fresh Host for restart; do not imply reactivation without a reviewed amendment. Existing reference pacing and retry limits remain scoped to their established configuration until revised.

For capabilities, investigate whether SPEC-004's existing resolution mechanism can be reused with a more narrowly scoped raster vocabulary. The producer, raster backend, surface/display and Host resource policy remain conjunctive contributors to `EffectiveRasterPresentation`; do not manufacture an alternative realization's result using fake raster facts. Host exposes the effective capabilities of the actual composition to the application, without rerunning the raster resolver inside the endpoint or confusing health with capability. A separate resolver or new universal capability taxonomy is not selected here.

### 17.4 Three Host families, one initial realization family

| Concern | macOS Dynamic / Static | Linux / Raspberry Pi Dynamic | Generic Zephyr / nRF52840 Static |
| --- | --- | --- | --- |
| Portable UI, semantics, layout, lowering and normalized operations | Existing shared contracts | Same | Same |
| Host coordination | Common obligations; profile-appropriate implementation | Same | Same |
| Runtime | Existing Dynamic and Static | Existing Dynamic | Existing Static |
| Graphics subsystem | Existing full-surface RGBA8888 path | Existing tiled RGB565 BE path | Existing bounded tiled RGB565 BE path |
| Presentation | Native window adapter | Linux framebuffer adapter | Board-provided display driver / transport |
| Execution | AppKit/native event binding | Linux execution/wake binding | Zephyr or external scheduler binding |
| Input | Native normalization | Linux normalization | Board-provided normalization |
| Storage | Profile-appropriate | Bounded region storage | Fixed / caller-provided finite storage |
| Composition | Native reference variants | Pi reference preset | nRF52840 DK + TFT reference preset |

These are proposed selections consistent with §3.10 and §7, not newly demonstrated implementations. The existing raster family is sufficient in principle for all four configurations; actual algorithm sharing is unverified. The common Host must not depend on the pixel encoding, dimensions, tile size or physical submission choices of these presets.

- **macOS:** qualify native startup, event context, external application consumption and both profiles; no new desktop renderer is required by the hypothesis. Standalone versus embedded native window convenience remains an API decision.
- **Linux:** keep execution and display contracts independent of the Pi board identity; preserve ARMv6/PiScreen evidence boundaries and use the Pi preset for concrete selections. Prove a display replacement at the documented raster seam rather than imply every Linux display interface is supported.
- **Zephyr:** keep the common integration independent of the reference board and TFT controller. Qualify real Embedded Swift compiler/link inputs, C bridge, existing scheduler and driver ownership, finite storage and externally accessible application bindings. Connected transfer timing remains a separate evidence concern; successful host rehearsal or cross-build does not resolve it.

### 17.5 Potential migration blockers (not confirmed defects)

| ID | Risk / question | Discriminating investigation | Decision routing |
| --- | --- | --- | --- |
| B1 | Reference-specific Host graph/validator | Inventory universal versus analyzer-specific roles and checks; migrate a minimal external counter without copying application-specific machinery. | H-01, H-02, H-09, H-14; A/C/E |
| B2 | Static storage provisioning | Build an independent Static consumer with explicit finite application/state/workspace inputs; verify legal storage access, no handwritten internal offsets, no privileged package access and existing profile guarantees. Inspect generated inputs and P08 lifetime obligations. | H-02, H-03, H-10, H-13, H-14; A/D/E |
| B3 | Package visibility and dependency closure | Inventory actual public/package/SPI types, manifest products and build inputs; prove external adapter and consumer compilation on the supported toolchains. Avoid exporting internals merely for convenience. | H-03, H-13, H-17; A/E |
| B4 | Raster-specific capability and endpoint coupling | Trace `EffectiveRasterPresentation`, surface/payload types and contribution schemas through common signatures; test a neutral endpoint fixture; retain existing raster validation semantics. | H-01, H-04, H-09, H-15; A/C |
| B5 | Platform execution and lifetime | Exercise native, external and RTOS-driven opportunities, failed attachment/activation, outstanding transfer, input/wake and safe retirement with external ownership. Qualify callback context and progress. | H-06–08, H-12–13, H-17; B/E/F |

B1–B5 are investigation identifiers local to this paper. A blocker is established only by evidence of a conflict with a required outcome. Resolve or explicitly dispose of actual blockers before accepting the affected design; do not defer a necessary guarantee simply because the corresponding implementation is difficult.

### 17.6 Extensibility without expanding initial scope

The desired localization below is a hypothesis derived from T-01–T-43 and §4.7. It does not select additional hardware, mandate new implementations or prove compatibility.

| Alternative realization/integration class | Likely local change | Common-boundary sensitivity |
| --- | --- | --- |
| Replacement transfer-based display | Device/transport adapter | No common Host change if existing obligations hold. |
| Packed or stateful update display | Encoding, storage, raster/presentation strategy | Preserve runtime semantics; inspect family-specific limits. |
| Continuous scanout | Resource leasing, retirement, presentation progress | Common lifetime contract must not equate frame completion with release. |
| Independently serviced device | Device service binding, power coordination | Common execution must not assume work exists only for dirty frames. |
| Accelerated or heterogeneous rendering | Specialized subsystem, synchronization and fallback | Preserve ordered operation meaning and ownership. |
| Command-based / device-resident graphics | Alternative endpoint, command admission and resource residency | Qualify common endpoint; no obligatory CPU pixel surface. |
| Existing firmware / external composition | Attachment, resource authority, execution and build binding | No obligation to own the product executable or startup. |
| Compatibility frontend / alternative producer | Future adapter and producer contract | Separate investigation; no implicit relaxation of one-shot semantics. |
| External semantic execution | Separate architecture decision | Not assumed to be a conforming presentation backend. |

The first three Host families should not implement abstractions for all these classes. They should preserve the common semantic boundary and make specialized variability local. Validate the boundary with the four inexpensive probes in §14.1, not by creating new production backends. If a probe exposes an actual common restriction, compare removing that restriction with retaining the simpler existing design; preserve explicit limits where extension is not justified.

### 17.7 Near-term role coverage

The following dispositions annotate the exact forty IDs from §11.1. **Near-term** means a candidate outcome in the proposed delivery boundary, not an implemented or accepted guarantee; **Partial** means only a bounded portion is proposed now; **Future** means the principal outcome is outside this delivery. Evidence must still be obtained for every near-term outcome. Preserve the underlying role wording and H references in §11.1.

| ID | Role / need | Proposed coverage | Evidence / limitation |
| --- | --- | --- | --- |
| R01.1 | Maintainer — evolve Core independently | Near-term | External adapter changes without Core edits |
| R01.2 | Maintainer — bound support | Near-term | Identify supported combinations without implying universal coverage |
| R01.3 | Maintainer — prevent regressions | Near-term | Rerun portable semantics and target checks after change |
| R01.4 | Maintainer — extend without Core modification | Near-term | Independent package implements adapter |
| R02.1 | Hobbyist — quick generic bring-up | Near-term | First screen using available display API, no board-specific Host |
| R02.2 | Hobbyist — minimal platform code | Near-term | Clean consumer does not copy reference-app wiring |
| R02.3 | Hobbyist — develop without device | Partial | Native desktop and controlled tests now; target-aware simulation deferred. |
| R02.4 | Hobbyist — progress toward customization | Near-term | Replace display integration while preserving view/state |
| R03.1 | Indie / known hardware — ready preset | Near-term | Build a known reference without assembling internal machinery |
| R03.2 | Indie — configure peripherals | Near-term | Change supported input or display settings and revalidate |
| R03.3 | Indie — verified compatibility | Near-term | Distinguish verified defaults from unverified overrides |
| R03.4 | Indie — test off-board | Partial | Repeat logical tests off-board; no board-specific simulation guarantee. |
| R04.1 | Commercial — reproducible dependencies | Near-term | Independent rebuild of identified release |
| R04.2 | Commercial — predictable resources | Partial | Keep current profile guarantees and known capacities; new cost models and measurement infrastructure deferred. |
| R04.3 | Commercial — diagnostics and tests | Near-term | Identify failed constraint and reproduce failure |
| R04.4 | Commercial — support and updates | Partial | Record support and compatibility scope now; broader mature update guarantees remain open. |
| R05.1 | Hardware integrator — public contracts | Near-term | Integrate outside repository without privileged access |
| R05.2 | Hardware integrator — replace components | Near-term | Substitute display or service without new runtime |
| R05.3 | Hardware integrator — lifecycle/resource access | Near-term | Failed activation and outstanding work preserve external resources |
| R05.4 | Hardware integrator — validate and publish | Near-term | Independent consumer builds and exercises adapter |
| R06.1 | Component vendor — reusable adapter | Near-term | Publish adapter independently of full Host |
| R06.2 | Component vendor — board independence | Near-term | Reuse same adapter across two suitable transports |
| R06.3 | Component vendor — demonstrate/test | Near-term | Verify region, encoding, error and completion behavior |
| R06.4 | Component vendor — declare compatibility | Near-term | Consumer identifies compatible combinations and limits |
| R07.1 | Board vendor — turnkey integration | Near-term | External app starts with vendor defaults |
| R07.2 | Board vendor — hardware defaults | Near-term | Identify revision, wiring, owned/borrowed devices |
| R07.3 | Board vendor — generic and optimized variants | Partial | Allow family-local alternatives; do not require new optimized implementations. |
| R07.4 | Board vendor — maintain compatibility | Partial | Version identity and rerunnable evidence now; broader vendor support policy remains open. |
| R08.1 | Community — publish independently | Near-term | Install integration without Core changes |
| R08.2 | Community — reuse integrations | Near-term | Reuse another provider's component in a new preset |
| R08.3 | Community — explicit ownership | Near-term | Locate responsible maintainer for failure |
| R08.4 | Community — succession and verification | Partial | Reproducible release and responsibility records now; succession automation and broader governance deferred. |
| R09.1 | QA — deterministic execution | Near-term | Identical script produces equivalent logical observations |
| R09.2 | QA — substitute dependencies | Near-term | Replace clock, input and target independently |
| R09.3 | QA — time/input/capture | Near-term | Assert state, ordered operations and frame outcomes |
| R09.4 | QA — compare hardware and virtual observations | Future | Full hardware/simulation comparison is future work; configuration-labelled logical and physical observations remain useful now. |
| R10.1 | Product integrator — combine providers | Near-term | Build mixed-provider stack with explicit compatibility |
| R10.2 | Product integrator — shared resources | Near-term | UI and another peripheral consumer coexist safely |
| R10.3 | Product integrator — validate whole assembly | Near-term | Reject incompatible combination with actionable report |
| R10.4 | Product integrator — maintain across upgrades | Partial | Identify configuration changes and affected checks; comprehensive upgrade infrastructure deferred. |

This classification yields 31 near-term, eight partial and one future outcome. It is a scope hypothesis, not an acceptance score. In particular, independent publication means ordinary package distribution and documented consumer access, not a registry; independent adapters are initially demonstrated within the existing raster family; a foreign bridge requires real compilation; one shared-resource scenario is not a universal arbitration system. Revisit the classification with the current accepted Proposal before fixing RFC scope.

### 17.8 Evolutionary migration and evidence ordering

The sequence below expresses dependencies and suggested investigation order, not iterations or a committed implementation schedule. Work may overlap when the required contracts are established. Validate a thin external consumer early so hidden provisioning costs are discovered before committing to a public abstraction.

| Step | Work | Evidence / exit observation |
| --- | --- | --- |
| 1 | Refresh actual owner and dependency audit against a named source revision. | Imports, signatures, package access, current Specs/ADRs and affected owners recorded. |
| 2 | Separate reference application composition and qualify external Static inputs. | Counter can exercise the candidate boundary; Signal Analyzer-specific wiring is identifiable and removable without loss of behavior. |
| 3 | Encapsulate existing raster family without redesigning it. | Common boundary has no obligatory raster-specific dependency; existing family-specific contracts still apply. |
| 4 | Establish common coordination using existing execution, validation and failure owners. | Preset and custom composition share applicable lifecycle, capability and ownership obligations; no duplicate engines. |
| 5 | Qualify the three named Host families / four configurations. | Actual target builds and appropriately scoped connected evidence, with exceptions separately recorded. |
| 6 | Validate independent consumption and migration. | External counter, migrated Signal Analyzer, recording display adapter, supported foreign bridge and documented setup; no copied framework wiring or privileged access. |
| 7 | Challenge common boundary with §14.1 probes and review all role dispositions. | Concrete dependency and conformance observations, with unresolved extensions explicitly scoped. |

Do not postpone basic dependency probes or external-consumer compilation until the end. A failure at an earlier boundary may require revising the proposed decomposition. Keep the original reference behavior as a regression control; remove bespoke bootstrap only when the supported replacement satisfies its responsibilities. Preserve established resource obligations and source/build identities; no new quantitative approval threshold is proposed.

### 17.9 Candidate architecture review gates

These qualitative gates translate the feasibility hypothesis into reviewable claims. They are not new accepted Proposal criteria, and some require implementation evidence rather than RFC prose. RFC review should identify the contract and evidence path; subsequent Spec/implementation review should record actual results. Never mark an unexecuted test as passed.

| ID | Gate | Expected observable evidence | Routing |
| --- | --- | --- | --- |
| AG-01 | Foundation preservation | Existing portable UI, operation ordering, identity, action and failure fixtures remain equivalent. | A/B/F; H-04, H-12, H-14 |
| AG-02 | Raster preservation | Existing full and tiled realization contracts and golden results are reused for nearest targets, without requiring a new rasterizer. | A/E/F; H-04–06 |
| AG-03 | Dependency independence | Common Host signatures and imports do not require family-specific pixel storage or payloads; narrow neutral endpoint probe. | A/C; H-01, H-03, H-15 |
| AG-04 | External consumption | Clean external counter and adapter use supported products and contracts, not Signal Analyzer bootstrap, internal offsets or privileged access. | A/E; H-02–03, H-13–14 |
| AG-05 | Reference coverage | Four configurations use common coordination semantics; actual toolchain and connected evidence separately identified. | E/F; H-11–14 |
| AG-06 | Static integrity | Existing finite storage, zero-heap and applicable configured resource/ledger obligations preserved. | A/D/E; H-02, H-10, H-13 |
| AG-07 | Controlled extensibility | Alternative endpoint, externally managed and minimal probes do not need artificial components; no mandatory universal graph. | A/B/F; H-01–03, H-07–08, H-12 |
| AG-08 | Role traceability | Each architectural choice has relevant R identifiers, scenarios, candidate Spec obligations and an evidence/disposition record. | All clusters; §11.1, §15.2 |

### 17.10 Specification impact and RFC preparation

| Contract | Candidate impact |
| --- | --- |
| SPEC-002 | Preserve portable foundation; inspect external distribution and visibility. |
| SPEC-003 | Preserve failure meaning and containment. |
| SPEC-004 | Investigate separation of shared mechanism, raster vocabulary and effective application-facing capabilities. |
| SPEC-005 | Preserve exact text-resource semantics. |
| SPEC-008 | Preserve normalized rendering and lowering semantics. |
| SPEC-009 | Qualify common endpoint and external execution binding; retain one-shot and admission guarantees. |
| SPEC-012 | Preserve Canvas/path/stroke semantics. |
| SPEC-013 | Qualify external finite storage provisioning; preserve profile guarantees and scoped access. |
| SPEC-014 | Keep existing raster contracts authoritative for their family; investigate only demonstrably necessary changes. |
| SPEC-015 | Primary candidate for generalizing assembly, validation, lifecycle and application-specific configuration. |
| SPEC-001/010/011 | Check reference workload, observable state and interaction integration during migration; no independent full audit claimed. |

The current accepted specifications and amendments remain authoritative. Any approved successor or amendment must be explicit; moving a responsibility in a conceptual diagram cannot change an existing guarantee. Consult applicable ADRs and the current Proposal before selecting the RFC boundary. Use H-01–H-18, T-01–T-56 and clusters A–G rather than multiplying decision documents per module, blocker or gate. An RFC should explain why its selected concerns form an independently reviewable cluster, compare alternatives and identify required evidence; ADRs and Specs follow the project lifecycle. Preserve simulator, GiftUI Try, new realization families and comprehensive resource accounting/optimization as Future Work. Existing approved resource constraints are not waived by deferring new tooling or numerical budgets.

### 17.11 Assessment and unresolved evidence

At the documented-contract level, the preferred direction appears consistent with existing semantic owners and the three nearby Host families. Its strongest migration argument is that existing specialization can remain intact; its greatest uncertainty is whether the actual public and Static binding boundaries permit independent consumption without widespread changes. The next design effort should test that hypothesis before committing to a generalized interface. The role coverage assessment identifies useful near-term outcomes without requiring every long-term ecosystem feature.

No source refresh, compiler experiment, measurement or hardware test is established by this review. Actual effort, implementation sharing, package dependency closure and target conformance remain unknown. The proposed common-boundary shape and all dispositions above are discovery input, not accepted ADRs or a change to supported configurations.

## 18. Application integration and session boundary review

This fourth sensitivity review examines how a client project consumes GiftUI, rather than how a graphics subsystem realizes output. It extends the existing-product review (§4.5, §11.4) and feasibility review (§17), without replacing their findings. The preferred direction remains semantic coordination and controlled composability: the Host should be independent of unnecessary assumptions about both its containing application and the internal realization of its graphics subsystem. The following are design hypotheses, not accepted ADRs or new delivery commitments.

### 18.1 Application, environment and session boundaries

Distinguish the following conceptual responsibilities; they need not become separate modules, protocols or runtime objects.

```text
Containing environment (native application / firmware / test runner / future tooling)
    Application definition: UI, model bindings, actions, required dependencies
    Composition authority: configuration, provisioned resources, environment bindings
        GiftUI Host / admitted UI session
            UI execution | Graphics subsystem | Execution binding
```

The application definition is independent of the launcher where practical. A convenience entry point, explicit composition root, existing product or test runner may construct a compatible session from the same client UI. The containing environment does not automatically grant the session all its capabilities or resources. The Host coordinates the session within its granted authority, not necessarily the entire process, window, product or display. This does not require a universal ApplicationDefinition or ContainingEnvironment abstraction.

Four guiding refinements consolidate the review:

- **Application and launch independence:** convenience entry points use the same supported integration contracts as explicit composition; portable client UI and its required dependencies are not inseparable from an executable entry point.
- **Explicit session boundaries:** distinguish application state, session state, shared resources, presentation scope and failure containment.
- **Environment independence:** capabilities, resource facts and execution semantics refer to the admitted composition, not automatically to the containing environment.
- **Controlled adoption:** allow progression from a minimal example to explicit integration without unnecessary changes to application semantics; future compatibility and tooling build on existing boundaries rather than privileged paths.

### 18.2 Integration scenarios and coverage

These are use cases for the common Host, not eight new Host types. Assessments concern the proposed architecture, not demonstrated delivery readiness.

| ID | Scenario | Existing coverage | Residual question / disposition |
| --- | --- | --- | --- |
| I1 | Demo / Quick Start | Presets and generic bring-up | Ensure convenience API parity; count hidden build inputs and provisioning (T-44). Near-term. |
| I2 | New standalone application | Preset or custom composition, native/external execution | Separate application definition from launch mechanism (T-45). Near-term. |
| I3 | Existing product, full UI replacement | External composition root, attachment, driver reuse | Bind external application state without relocating the entire product model (T-46). Near-term for bounded consumer. |
| I4 | Embedded UI subsystem | Borrowed resources and external lifecycle authority | Investigate session extent, coordinates and containment; bounded embedding now, arbitrary regions not committed (T-47–49). |
| I5 | Coexisting UI stacks | Shared-resource arrangements and presentation authority | Build-time selection and bounded sequential access are candidate exercises; safe handover, concurrent instances and spatial composition need investigation (T-48–50). |
| I6 | GiftUI Try | Replacement boundaries, alternative producers, external caller | Compatibility facade acts as Host client; lifecycle translation and semantic coverage are Future Work (T-51–52). |
| I7 | Automated test environment | Controlled time, input, execution, recording adapters | Repeated independent session construction and scoped observations (T-53, T-55). Near-term. |
| I8 | Simulator environment | Substitutable services and reference identity | Separate containing and target environments, control/observation and packaging; Simulator remains Future Work (T-54–56). |

### 18.3 Application definition and external state

A demo launcher should not depend on package-private privileges unavailable to an independent explicit consumer. A preset may hide details, but must not create a second semantic execution path. Verify that the same portable client declaration and required bindings can be launched by a native composition and a controlled test composition. Different Static/Dynamic builds may still require profile-specific finite adaptation and provisioning; no automatic cross-profile or arbitrary application lowering is implied (T-44–45).

| State scope | Candidate authority |
| --- | --- |
| Product state and services | Existing product / application |
| Application model | Application or explicit model adapter |
| UI-local state | Applicable runtime instance |
| Derived rendering state | Runtime / backend according to existing contracts |
| Device state | Device integration / presentation owner |

External state integration must preserve identity, admitted facts, action meaning and scoped model access. Do not substitute a second authoritative product model merely to satisfy a Host factory, nor permit uncontrolled mutation through a bridge. Investigate existing SPEC-015 application bindings together with the applicable runtime contracts and §17.3; retain explicit finite storage, model lifetime and synchronization requirements (T-46).

### 18.4 Presentation scope, session identity and failures

The physical display extent, available layout extent and session presentation scope are not necessarily equal. A containing UI might grant a region or a separate target. Investigate coordinate authority, input transformation, clipping, resize/reconfiguration, protection of neighboring output and ownership of composition. Do not generalize full-screen reference assumptions into Host invariants. A conforming existing raster endpoint need not support arbitrary nested regions; multi-framework compositing remains deferred (T-47).

| Scope | Examples to classify during audit |
| --- | --- |
| Process / firmware | System infrastructure and intentionally shared facilities |
| Platform | Hardware services, external scheduler |
| Application | Product model and service ownership |
| Host session | Runtime identity, effective capability configuration, registrations and routing |
| Frame transaction | Temporary state, admitted work and resource borrows |

Audit mutable globals, singleton configuration, caches, root model storage, callbacks and identifiers for scope and lifetime. Shared immutable resources or externally managed services may remain shared; session-specific state should not become global without a justified contract. Sequential isolation is a useful immediate probe; concurrent sessions are not a required capability. Use a fresh session after terminal retirement; do not infer a restart/reset API or waive existing storage retirement rules (T-48, T-53).

Distinguish operation failure, terminal session failure, shared-service failure and product/process failure. Preserve existing failure categories, precedence and original diagnostics. The Host must not assume authority to terminate a containing product merely because its own session fails. Conversely, do not promise that all faults can be contained or recovered: shared-resource and unrecoverable platform failures may require escalation by the owning environment. Determine the observable failure boundary and cleanup obligations against SPEC-003/009/015 (T-49).

### 18.5 Coexistence and authority transfer

| Coexistence model | Candidate scope |
| --- | --- |
| Build-time replacement | Alternative compositions, no runtime handover required |
| Exclusive sequential access | Bounded authority-transfer exercise; exact guarantees to investigate |
| Spatial coexistence | Future investigation of region isolation and coordinates |
| Layered composition | Future compositor/integration concern |
| Independent targets | Future or separately authorized composition; shared services still require coordination |

For sequential transfer, distinguish withdrawal of new admission, retirement of old work and callbacks, transfer of presentation/input authority, and admission of the new session. A delayed old transfer must not overwrite the new owner's output; stale callbacks must not mutate retired session state. Merely releasing a bus lock does not prove safe authority transfer. Continuous consumers may need explicit retirement or transfer of storage obligations (§8.5). Define behavior when quiescence cannot be proven; never grant unsafe reuse simply because a timeout expired. This refines T-19 and existing attachment/terminal retirement obligations, not an instruction to build a universal handover coordinator now (T-50).

### 18.6 Compatibility facade as a Host client (Future Work sensitivity)

A future compatibility facade may be the caller of Host rather than a native GiftUI launcher. It may translate initialization, update, callbacks, error reporting and teardown from an existing API into admitted session operations. Keep caller independence in common contracts now; do not select a foreign ABI, frontend mapping or lifecycle translation algorithm. A global legacy initialization model does not imply that GiftUI itself needs global state. Compatibility of lifecycle, operation semantics, producer lifetime and error behavior requires independent evidence; do not equate adapted API coverage with effective GiftUI capabilities. T-20–21 and T-25 remain applicable (T-51–52).

### 18.7 Test and future Simulator environments

A test runner is a supported design exercise for controlled execution. It constructs a session, supplies controlled time/input/opportunities, observes outcomes, retires the session and constructs another. Check for stale registrations, queued work, model state or resource access between runs. It need not expose a general reset operation or support concurrent sessions.

A future Simulator is both a possible provider of virtualized dependencies and a containing tooling application. Its own UI, scheduler, resources and capabilities are distinct from those of the client session. Target capability facts must come from the selected target composition, not accidentally from the desktop environment. Actual host measurements must not be presented as target measurements. This is a Vision sensitivity, not a Simulator architecture selection (T-54).

Keep control (time, events, execution opportunities), observation (outcomes, diagnostics, recording), configuration (selected target/profile), and internal implementation distinct. Expose only justified observations and controlled operations; do not grant arbitrary mutable access to runtime internals. Existing recording fixtures provide an immediate way to test this boundary, including logical versus physical evidence (§10). Rich tooling remains deferred (T-55).

Statically linked clients, isolated processes, dynamically loaded modules and future interpreted representations are possible packaging alternatives, not selected designs. Do not require dynamic loading, stable binary ABI, arbitrary executable loading, in-process simulation or a frontend-neutral IR for the present Host. The future Simulator needs an independent decision about packaging, isolation and fidelity (T-56). Section 20 extends this sensitivity review with proposed guardrails and candidate evidence for the existing Host RFC.

### 18.8 Role sensitivity and nearest-scope implications

| Role | Additional design concern | Findings |
| --- | --- | --- |
| R01 Maintainer | Avoid privileged demo architecture; audit session-specific global state. | T-44, T-48 |
| R02 Hobbyist | Move from quick start to explicit composition without unnecessary UI rewrite. | T-44–45 |
| R03 Indie / known hardware | Reuse client UI in native launch and controlled tests. | T-45, T-53 |
| R04 Commercial developer | Preserve product state, contain failures and permit safe incremental adoption. | T-46, T-49–50 |
| R05 Hardware integrator | Explicit presentation scope, authority transfer and caller independence. | T-47, T-50–52 |
| R06 Component vendor | Define instance scope, shared access and retirement obligations. | T-48, T-50 |
| R07 Board vendor | Preset launcher is not the only path to consuming a board integration. | T-44–45, T-56 |
| R08 Community maintainer | Independently maintained launchers and adapters use supported boundaries. | T-44, T-51–52 |
| R09 QA / test author | Repeatable construction, controlled environment and observations. | T-48, T-53–56 |
| R10 Product integrator | Distinguish embedded session scope, product state, failures and authority. | T-46–50, T-54 |

The existing 40 role requirements and §17.7 scope classification are preserved as hypotheses. The review adds evidence paths rather than silently upgrading partial or deferred outcomes to delivered support.

### 18.9 Finding register and RFC routing

| ID | Finding | Disposition | Existing decisions / clusters |
| --- | --- | --- | --- |
| T-44 | Convenience API parity | Clarify now | H-01–03, H-11, H-14 / A,E |
| T-45 | Application definition versus launch mechanism | Clarify now | H-01–03, H-13–14 / A,E |
| T-46 | External application state integration | Clarify; audit binding semantics | H-02–03, H-07, H-14 / A,B,E |
| T-47 | Presentation scope and coordinate authority | Conditional rework if current contract prevents bounded embedding; broader composition deferred | H-04–06, H-08 / A,B |
| T-48 | Session identity and state isolation | Investigate; sequential isolation first | H-01, H-08, H-12 / A,B,F |
| T-49 | Failure containment at integration boundaries | Clarify now | H-08–09, H-12 / B,C,F |
| T-50 | Quiescence and authority handover | Clarify retirement; broader handover deferred | H-05, H-07–08 / B |
| T-51 | Caller-independent Host coordination | Clarify now | H-01–03, H-17 / A |
| T-52 | Explicit lifecycle adaptation | Future Work sensitivity | H-07–08, H-17 / A,B |
| T-53 | Repeatable session construction and test isolation | Clarify now | H-08, H-12 / B,F |
| T-54 | Containing environment versus target environment | Clarify capability scope now; Simulator deferred | H-09, H-15, H-18 / C,F |
| T-55 | Instrumentation boundaries | Clarify minimal observations now | H-09, H-10, H-12, H-18 / C,D,F |
| T-56 | Application packaging versus execution environment | Future Work sensitivity; preserve external build independence | H-03, H-13, H-17–18 / A,E |

Use this register alongside §15.4, not as a separate mandatory RFC or new set of normative requirements. Candidate Spec outputs are composition/launcher obligations, model bindings, session-scoped state and resource access, failure/retirement behavior, effective capability scope and test observations. Exact interfaces and changes require review of the current authoritative contracts.

### 18.10 Boundary probes and evidence

| Probe | Observable result sought | Existing gates / blockers |
| --- | --- | --- |
| Same application, two launchers | External counter UI is consumed by native preset and controlled runner through supported contracts; profile-specific inputs explicit. | AG-04, AG-06–08; B1–3 |
| External application model | Existing product owns model and services; admitted events and actions preserve semantics and scoped access. | AG-01, AG-04, AG-08; B1–2 |
| Independent sequential sessions | First session retires; next session starts without stale state, callbacks or unsafe resource reuse. | AG-06–08; B2, B5 |
| Bounded embedding | External product retains its lifecycle and grants only necessary presentation/input/resource authority; extent assumptions identified without requiring a compositor. | AG-03–04, AG-07–08; B5 |
| Alternative caller fixture | A small wrapper invokes the supported coordination boundary without the native launcher or privileged internals. | AG-04, AG-07–08; B3, B5 |

Use recording/fake implementations where sufficient, and actual independent compilation for public and Embedded boundaries. Add negative observations for invalid composition, stale callbacks, failed attachment and mismatched capability scope where applicable. A probe passing at a logical boundary does not establish device conformance, full compatibility or Simulator fidelity. No new quantitative budget or mandatory platform is introduced.

### 18.11 Scope and assessment

Prioritize launcher parity, application-independent composition, external model binding, scoped state and authority, failure containment, sequential test isolation, effective capability scope and narrow observations in current RFC preparation. Investigate full-display assumptions, simultaneous Host instances, safe transfer and reattachment without committing to generalized support. Keep Simulator, dynamic application loading, GiftUI Try, foreign UI API emulation, mixed-framework composition and automated migration tooling in Future Work. Existing specifications, one-shot handoff, Static guarantees and target matrix remain authoritative.

The review supports the preferred direction at a conceptual level. The strongest additional guardrail is double independence: common Host neither prescribes the containing application's architecture nor the graphics subsystem's internal pipeline. No new source audit, compiler experiment, hardware test or measured cost is established. Global state, coordinate boundaries, external model binding and actual public entry points remain evidence gaps; resolve them before claiming implementation feasibility or conformance.
## 19. Input subsystem integration review

This review extends the controlled-composability and application-session investigations (§§4.7, 17–18) to input. It distinguishes portable interaction semantics from the physical acquisition of input and the Host's coordination obligations. The review uses a supplementary `main` baseline (see §16), not a re-audit of the earlier baseline or an approved change to existing specifications.

### 19.1 Established foundation and ownership

| Owner | Established responsibility | Host relevance |
| --- | --- | --- |
| Platform driver / adapter | Sample, decode, calibrate and convert physical coordinates into checked logical geometry | Replaceable platform realization; no action or model authority |
| `GiftUI` / SPEC-002 | `PointerPhase`, `NormalizedPointerEvent`, bounded source, sequence, ordinal and presentation identities | Framework and Integration SPI (`package` visibility), not yet an independent public adapter API |
| `GiftUIHostConfiguration` / SPEC-015 | Target-local normalized input gate, source eligibility, coordination with physical presentation, activation and teardown | Existing candidate for reusable Host infrastructure |
| `GiftUIExecution` / SPEC-009 | Bounded admission, provenance revalidation, sequence/capture state, sealing and serialized execution | Runtime-owned semantics; do not replicate in external drivers |
| `GiftUIInteraction` / SPEC-011 | Committed bound action records, clipped hit regions, paint order and gesture resolution | Portable semantics; no platform, backend or model ownership |
| Runtime coordinator / SPEC-009/010/011 | Join action and model generations, final validation, synchronous typed action dispatch in mutation phase | Target composition supplies handler and model access; Host does not perform hit testing or dispatch |

The normalized event contains phase (`down`, `move`, `up`), logical position, source ID (UInt16), sequence ID, ordinal and presentation revision (each UInt32). It carries no raw OS event, device pointer or platform object. All raw identity patterns are opaque valid values at the Foundation boundary; allocation, checked progression and exhaustion are governed by the producing integration and Execution. A cancellation fact is not a fourth pointer phase. Presentation-independent input requires a separate approved contract, not a sentinel revision.

```mermaid
flowchart TD
    SRC[Physical source or external event provider] --> AD[Platform normalization and calibration]
    AD --> G[Target-local input gate]
    PR[Physical presentation eligibility] --> G
    G --> Q[Bounded runtime admission]
    Q --> SEAL[Execution sealing and sequence validation]
    SEAL --> HIT[Interaction gesture resolution against committed routing]
    HIT --> ACT[Runtime mutation-phase action dispatch]
    ACT --> MODEL[Current observable model]
    MODEL --> DER[Derivation and frame handoff]
    DER --> PR
    G -.-> WAKE[Host wake / execution binding]
    WAKE -.-> SEAL
```

The diagram is a logical flow, not an assertion that every target has identical queue ownership or a synchronous physical display update. Platform adapters do not see hit maps, handlers or models; backends consume render operations, not input or application actions. The runtime coordinator is the first owner permitted to join semantic, layout, Interaction, Rendering and Observable State contracts.

### 19.2 Presentation-coupled input: preserve the existing safety invariant

SPEC-009/011/015 distinguish semantic publication, accepted frame handoff, committed routing revision and physical presentation eligibility. A candidate frame ID is not input provenance. Interaction commits the complete routing table and hit regions only on accepted handoff; refusal discards the candidate and preserves the prior routing state. Physical presentation may lag logical acceptance. Input is eligible only after the first accepted physical presentation and while presentation remains available.

Three validation boundaries close distinct races: the target gate compares the observed physical revision with its locally eligible revision; runtime submission compares it with current committed routing; sealing checks it again before applying selected work. Stale or unknown events are rejected rather than deferred, relabelled or routed against a newer hit map. The target gate must cancel the affected sequence on invalid or lost phases; runtime revalidation and safe successor-down rules prevent stale capture from activating. The exact cancellation propagation across public adapter boundaries remains an investigation, not an assumption that every implementation exposes an explicit cancel API.

An admitted down captures only semantic identity and action generation. Move outside the captured region cancels the gesture; up admits an activation only for the same current enabled record. A newer presentation revision does not necessarily cancel an entire press if the exact bound record and generation remain unchanged and each event passes provenance validation. Final dispatch revalidates the action and current observable target generation, decodes the bounded typed action and borrows the current model for a synchronous handler call in `.mutating`. State-change and completion facts precede semantic actions in the sealed cycle. A handler is not invoked from a device callback, and an admitted activation is not independently queued or replayed following frame refusal. This behavior is especially valuable for Static storage and model replacement safety.

**Host implication (proposed):** input and presentation should be independently replaceable realizations coordinated through explicit eligibility, coordinate-space, lifecycle and execution obligations. A presentation subsystem must provide sufficient authoritative information for the Host to preserve the existing provenance invariant; it need not expose its pixel buffers or hit map. Do not substitute transfer acceptance, DMA completion, buffer retirement or the newest revision at callback processing time for evidence of the revision observed by the input producer. For delayed or ambiguous presentation (e.g. a slow E-Ink update), conservatively reject ineligible input under current semantics. Region-specific provenance, input against historical maps and alternative presentation policies are separate investigations, not implied extensions of SPEC-009.

### 19.3 Selective implementation observations

The supplementary source review inspected the following concrete paths; it did not execute tests or establish a complete platform call graph.

| Source | Observed implementation | Generalization opportunity / limitation |
| --- | --- | --- |
| `HostNormalizedInputGate.swift` | Configured single source, sequence allocator, synchronized/active/cancelled/quiescent state, physical revision, checked ordinal progression, submission to `ExecutionAdmissionSink` | Reuse gate semantics; assess per-source composition and exact cancellation propagation. Installing a revision does not by itself cancel every active sequence. |
| `PiScreenInputEventDecoder.swift` | Linux evdev record decoding, raw axes/contact state, calibration and aspect-fit transform, contact decoding on synchronization records | Keep device protocol and calibration local; reusable recorded-event fixture boundary. |
| `LinuxSignalAnalyzerPiInputPump.swift` | Polls touch device, maps contacts and supplies prior-sequence-complete proof based on decoder behavior, passes batch to lifecycle owner | Separate event acquisition from application-specific orchestration; preserve proof rather than assume all drivers have identical behavior. |
| `DynamicSignalAnalyzerPiInputCoordinator.swift` | Gate, capacity-limited array queue conforming to `ExecutionAdmissionSink`, application opportunity gate and target-specific fact admission | Existing Host/runtime adapter boundary; audit actual runtime validation and queue-drain semantics before extracting common machinery. |
| `StaticSignalAnalyzerNRFInputABI.swift` | Fixed-width C-compatible phase/coordinate/revision/proof arguments, explicit disposition/rejection encoding, `~Copyable` firmware-owned input storage and static coordinator | Evidence of a foreign-language-friendly representation, not proof of a universal public C ABI or physical touch conformance. Bounds 320 × 240 and single source are target-specific. Invalid ABI arguments return nil before gate admission; audit sequence cancellation at that boundary. |

SPEC-015 selects one normalized input source family and a bounded reference composition. SPEC-009 has separately configured active-source and event capacities; this does not establish general multi-device or multi-touch support. SPEC-011 is marked implemented in the supplementary baseline with approved exceptions for performance and missing connected evidence (FW-027/032 and FW-031/033). No new claim of hardware timing or connected validation follows from this review. macOS native delivery and the complete Zephyr firmware/interrupt path still require source and connected-evidence inspection.

### 19.4 Proposed integration boundary and controlled composability

| Logical responsibility | Candidate boundary | Authority / variability |
| --- | --- | --- |
| Input source | Physical acquisition or externally supplied event stream | Owned, borrowed or externally managed; polling, callbacks or other supported execution bindings |
| Input adapter | Device decoding, contact interpretation, calibration, logical coordinate conversion and physical sequence evidence | Replaceable; may reuse existing C/C++ drivers or OS facilities |
| Host input coordination | Source/session binding, presentation eligibility, enrichment with identities, cancellation, bounded delivery and wake coordination | Reuse existing gate and execution contracts; compose only justified common infrastructure |
| Runtime input admission | Validate provenance and sequence, seal, resolve gestures and dispatch | Existing focused owners; not a replaceable platform driver responsibility |

Prefer a narrow platform-normalized contact seam (phase, checked position, source association, observation/provenance and resynchronization evidence as appropriate) over requiring external drivers to manufacture complete runtime-visible `NormalizedPointerEvent` values. The exact type and allocation of correlation authority remain open. The driver may report a sample or observation token; the Host must not stamp an event with a revision unrelated to that observation. Compare an adapter-owned gate conforming to explicit obligations with a shared Host-owned gate; select the smallest public contract that avoids duplicated policy and preserves all validation. Do not require a separate package, object, dynamic registry or heap allocation for each logical responsibility. Static composition must retain existing finite storage, nonescaping borrowing and specialization guarantees.

The public boundary must support external compilation and a foreign-driver bridge without requiring `package` visibility or exposing runtime internals. A Swift integration API and a narrow C-compatible bridge can be independently designed; stable universal binary ABI is not a prerequisite. Existing application action handlers and model bindings remain separate from source integration. A render-only composition with no input is a useful design probe, not yet an authorized change to SPEC-015's required pointer reference configuration.

### 19.5 Cross-subsystem compatibility, lifecycle and resources

| Concern | Proposed Host obligation / investigation |
| --- | --- |
| Coordinate authority | Agree logical extent, orientation, scaling, origin, viewport, clipping and calibration with presentation; validate representability and mismatched transforms. Define authority for embedded regions (§18.4). |
| Source identity | Scope IDs, sequence allocation and pending events to one runtime lifetime; reject stale session callbacks, prevent aliasing on exhaustion; multiple source support remains bounded and optional. |
| Execution binding | Permit native event loops, polling and RTOS callbacks through supported serialized delivery; ISR acquisition is not permission to invoke runtime or model mutation. Establish synchronization, overflow and wake rules; avoid nested cycles. |
| Capacity and loss | Distinguish event, active-source, capture and action capacities; record where queues exist and their owners. Overflow or malformed input must not become an apparently valid release. Do not silently coalesce input phases under wake coalescing rules. |
| Lifecycle | Separate source ownership from subscription/delivery authority. Validate before activation; enable only after eligible presentation; stop delivery, cancel sequences, retire pending callbacks and quiesce before releasing owners. Terminal runtime restart uses fresh assembly. |
| Operational health | Distinguish configured input support from disconnected/unavailable source and presentation health. Preserve mandatory containment and focused failure outcomes before residual policy. |
| Resource evidence | Account for queues, per-source state, calibration/adapter buffers, callback/ISR bridging and adaptation overhead; establish storage ownership and profile suitability without introducing arbitrary quantitative thresholds. |

For capability resolution, SPEC-011 introduces no Capability or Trait; SPEC-015 validates a reference input/wake configuration. Do not describe proposed input capability vocabulary as implemented. Investigate whether pointer availability is an effective user-visible capability, a structural requirement, or both at different boundaries. The Host must validate composition compatibility, but need not force every configuration fact through `GiftUICapabilities`. Distinguish semantic capability (positional interaction), physical source characteristics (touch or mouse), resource limits (queue/source counts), policy (routing/overflow) and mutable operational health (disconnect). Any new typed contribution/resolution vocabulary requires an explicit RFC decision and applicable SPEC-004 amendment.

### 19.6 Integration scenarios and role-driven requirements

| Scenario | Candidate integration path | Observable evidence / boundary |
| --- | --- | --- |
| New application / known preset | Host-provided source and adapter with validated defaults | Start and use the same portable Button without client device code |
| Demo / experiment | Replace source or calibration with a small adapter or synthetic source | Same application semantics; no Core modification |
| Existing product / full replacement | Retain initialized input driver and product event loop; attach GiftUI delivery | External owner remains in control; no old-stack input dependency required |
| Dual stack / sequential authority | Product router owns physical source and transfers exclusive delivery after old sequence retirement | No double dispatch or stale old callbacks; bounded exercise first |
| Dual stack / spatial or layered coexistence | External router assigns contact ownership, coordinate scope and cancellation | Future investigation; do not multicast blindly or switch an active contact without defined transfer semantics |
| GiftUI Try / compatibility facade | Translate supported legacy input/lifecycle seam or reuse original drivers | Future Work; measure semantic mapping, unsupported operations and overhead independently |
| Controlled runner | Inject deterministic contacts and presentation facts through supported boundary | Test accepted/rejected input, stale revision, cancellation and resulting actions without physical device |
| Future Simulator | Virtual source plus target-scoped presentation/coordinate/limit model | Future Work; desktop input capability and timing are not target evidence |

An external event router is a possible product-owned component, not a universal Host feature. Existing applications may retain device ownership while GiftUI receives only a scoped subscription; the Host must not close, reset or reconfigure borrowed hardware without granted authority. The router must establish exclusive sequence ownership or an explicitly reviewed sharing policy, not accidentally activate both UI stacks. Driver reuse is independent of frontend compatibility and may be achievable before GiftUI Try.

| Existing role | Input-specific concern / observable outcome |
| --- | --- |
| R01 Maintainer | Evolve portable interaction independently of drivers; reusable gate and conformance checks prevent per-target semantic forks. |
| R02 Hobbyist / Experimenter | Quick preset start, then replace a source or calibration without rewriting views or implementing sequencing. |
| R03 Indie / known hardware | Verified input/display pairing, documented overrides, off-board deterministic interaction tests. |
| R04 Commercial developer | Pinned driver/configuration, bounded delivery and failure behavior, resource evidence, controlled upgrades and external state integration. |
| R05 Hardware integrator / platform porter | Public source/adapter seam, foreign-driver reuse, explicit coordinates, ownership and execution context. |
| R06 Component vendor | Independently distributable input component with declared requirements, lifetime and reusable validation fixtures. |
| R07 Board vendor | Known board/display/input preset including pin/configuration and calibration assumptions, with exact verification scope. |
| R08 Community maintainer | Add and test external adapters without Core changes or private hardware infrastructure; distinguish declared from connected verification. |
| R09 QA / test author | Deterministic injection, observable admission/cancellation/action outcomes, reproducible negative cases and sequential session isolation. |
| R10 Product integrator | Reuse an existing event loop and driver, scope input authority, prevent double activation, retire callbacks without taking over product lifecycle. |

This supplements the existing role matrix and its 40 requirements; no new role or support commitment is created. Compatibility-facade authors and Simulator developers may require distinct future roles if their workflows cannot be represented by existing roles. Their likely needs include event translation, controlled observation and fidelity boundaries; these are hypotheses, not accepted personas or current requirements. Accessibility tooling and the potential accessibility tooling author role are explicitly designated Future Work and will be investigated separately. No accessibility role or support commitment is added to the current matrix.

### 19.7 Future input families and architectural guardrails

Keep the initial reference delivery pointer-oriented. A GPIO button or encoder may drive application-specific facts through a separately authorized application path today; that does not establish generic GiftUI keyboard, focus or semantic activation support. Avoid synthesizing arbitrary pointer coordinates merely to fit the existing contract. Later input families need their own correlation, cancellation, routing, action and capability semantics where applicable.

| Potential extension (Future Work) | Design pressure to retain now |
| --- | --- |
| Keyboard, discrete buttons, rotary encoder and D-pad | Do not make all future input presentation-coupled or coordinate-based; investigate focus/navigation and semantic activation separately. |
| Multiple devices, multi-contact and advanced gestures | Scope identity and capacity explicitly; no assumption of a single global source; no current multi-touch guarantee. |
| Hover, drag, long press, repeat, stylus and pressure | Keep portable gesture semantics above drivers; future timing and capture rules require their own contracts. |
| Accessibility activation, alternative input and accessibility tooling (explicitly deferred) | Preserve semantic identity and action authority; avoid making physical hit testing the only possible future activation path. A dedicated later discovery should investigate semantic observation, accessible metadata and activation, platform integration, tooling and role requirements. No accessibility API, tooling implementation or conformance claim belongs to the initial Host RFC. |
| Hot-plug, suspend/resume and input power management | Separate source health and subscription authority from static capability; define retirement before identity reuse. |
| Input recording/replay and Simulator | Preserve controlled injection and observation seams; historical replay, fidelity and tooling remain unselected. |

### 19.8 Hardware Validation Lab and boundary probes

Use the existing reference configurations and optional diversity configurations as complementary probes rather than new mandatory support targets.

| Configuration | Input pressure / evidence sought |
| --- | --- |
| macOS native Host | Native event delivery, coordinate conversion and external application-loop integration; inspect actual implementation before claiming conformance. |
| Raspberry Pi / PiScreen | evdev acquisition, calibration, transform, physical sequence proof, bounded admission and actual connected behavior. |
| Zephyr / nRF52840 | Fixed storage, foreign-language bridge, execution context and cancellation; connected input validation remains distinct from source/ABI evidence. |
| Raspberry Pi + E-Ink (exploratory) | Simulate or measure prolonged physical presentation ambiguity; ensure no wrong-revision activation. |
| ESP32 E-Ink reader (exploratory) | Reuse existing drivers; discrete input exposes limits of pointer-only semantics. Not a supported target or a required new input family. |
| Controlled off-board runner | Deterministic contact injection with explicit revision and phase sequences; no physical hardware claim. |

Prioritize these review probes:

- External adapter compiles without internal package access, uses the same portable application action and reuses an existing driver; prove the static bridge does not require unbounded storage or escaping closures.
- Independent input and display implementations disagree on logical extent/orientation/calibration: reject invalid composition or explicitly prove the transform before activation.
- Submit against unknown/stale presentation, race a commit between gate and admission and between admission and seal; verify no retargeted activation. Delay physical presentation independently of handoff acceptance.
- Exercise loss, malformed phase, overflow, duplicate/gapped ordinal, source mismatch, safe resynchronization and exhaustion; verify cancellation and no identity reuse. Audit the actual ABI and queue boundaries, not only the abstract gate.
- Capture an action, then move/disable/remove/rebind it or replace the model before release/dispatch; verify no stale handler invocation. Unchanged record across a newer eligible presentation remains valid under SPEC-009/011.
- Use a borrowed driver and external event loop; stop or transfer scoped delivery, retire callbacks and construct a fresh session. Check that old input cannot affect the new session or activate two stacks.
- Compare dynamic/static logical outcomes for equivalent admitted inputs; record capacity/high-water observations and separate logical, physical and timing evidence. Reuse existing contract fixtures and connected evidence where applicable.

### 19.9 Finding register and RFC routing

| ID | Finding / question | Disposition | Existing decisions |
| --- | --- | --- | --- |
| T-57 | Input as independent subsystem; reuse of gate and admission semantics | Clarify now; preserve SPEC-002/009/011 | H-01–04, H-07, H-14 |
| T-58 | Public contact ingress and foreign-driver bridge | Audit visibility and select minimum external boundary | H-02–03, H-13–14, H-17 |
| T-59 | Presentation eligibility and observation provenance | Clarify now; alternative provenance models deferred | H-05–08, H-14 |
| T-60 | Shared coordinate-space contract | Clarify and validate reference pairing; broader region composition deferred | H-06–09, H-13 |
| T-61 | Source ownership, routing, cancellation and session retirement | Clarify now; shared/multi-stack routing beyond bounded exercise deferred | H-07–09, H-12 |
| T-62 | Execution context, queue ownership, wake and bounded loss | Audit actual paths; preserve serialized mutation and no replay | H-07–10, H-13–14 |
| T-63 | Input capability versus structural configuration, limits and health | Decide required validation projection; new capability vocabulary conditional | H-09–11, H-15 |
| T-64 | Multiple sources, no-input compositions and non-pointer families | Bound current scope; investigate extensibility without new semantics commitment | H-01–03, H-07, H-15 |
| T-65 | Deterministic input tests and physical validation | Extend reusable boundary evidence; retain approved connected-evidence exceptions | H-11–14, H-16, H-18 |
| T-66 | Compatibility facade, Simulator and future accessibility/input semantics | Future Work sensitivity; accessibility tooling explicitly deferred to dedicated later discovery; avoid blocking external callers and controlled injection | H-03, H-12, H-17–18 |

Route findings into the existing Host RFC preparation, not an independent mandatory input RFC. A focused future Interaction RFC may be needed for new event families or activation semantics. SPEC-015 is the likely primary generalization surface; SPEC-002/009/011/010 invariants are reuse candidates and remain authoritative unless an explicitly approved change is necessary. SPEC-003/004/013/014 require review where failure, capability, storage or presentation boundaries are affected. No exact amendment set, API, package split or implementation schedule is selected here.

### 19.10 Scope and assessment

The review supports the Host-as-coordinator direction: input already has a distinct integration seam and strong portable runtime semantics, yet requires coordination with presentation, execution and session authority. Generalize the assembly and external attachment surface rather than redesign Interaction. For initial delivery, preserve reference pointer semantics and demonstrate a supported replaceable input path, including external source ownership, coordinate compatibility, bounded delivery, eligibility, cancellation and controlled test injection. Broader device families, focus, gestures, multi-touch, advanced routing, Simulator and GiftUI Try remain deferred. The source review is selective; macOS and full firmware paths, actual cancellation propagation, queue ownership and runtime conformance, external compilation and hardware/performance evidence are still open. No new quantitative budget, supported hardware commitment or accepted architectural decision is established.

## 20. Future Simulator Developer — architectural sensitivity review

This review extends §18.7 from the perspective of a future developer of Simulator tooling, rather than a user of that tooling. It is a conceptual stress test of the preferred Host-as-coordinator direction, not a new supported role, a Simulator proposal or a source/conformance audit. The role matrix (§11), reference targets (§7) and proposed delivery boundary (§13) remain unchanged. The observations below are proposed guardrails and evidence questions, not accepted contracts.

### 20.1 Integration hypothesis and scope of control

A future Simulator may be an external consumer of Host composition infrastructure: it supplies virtual or hybrid subsystem implementations, constructs a client UI session, provides controlled execution opportunities and observes results. Its containing application may have its own UI stack and execution model. It need not be a special kind of Host or a privileged mode inside Core. The design hypothesis is that ordinary public integration boundaries suffice for such a consumer; validate that hypothesis rather than mandate a particular Simulator architecture.

| Potential need | Existing foundation | Remaining design pressure |
| --- | --- | --- |
| Substitute real and virtual components independently | §§4.7, 6.2, 6.6 | Avoid requiring a common physical origin; validate actual cross-component semantics and resource suitability. |
| Control session execution and time | §§6.2, 8.3, 10.1 | Audit hidden clock/executor dependencies and controllable progress. |
| Reproduce target properties | §§9.4–9.5, 18.7 | Separate actual execution facts, target model facts and effective session behavior. |
| Simulate input and presentation | §§5.4, 8.3, 19 | Preserve the same ingress, eligibility, completion and retirement contracts. |
| Inspect behavior and costs | §§9.2–9.7, 10.1, 18.7 | Permit optional boundary observations and pre-activation facts; do not expose arbitrary internals. |
| Launch and retire client sessions | §§8.4, 18.1–18.5 | Avoid unnecessary process-global authority; establish sequential isolation. |
| Exercise different runtime profiles | §§12, 17, 18.3 | Keep profile, target and execution choices distinct where technically feasible; establish evidence separately. |

A hybrid composition (e.g. desktop execution with a physical display or a real driver over a controlled transport) is a useful conceptual counterexample to the assumption that all components must be either real or simulated. This is not an additional supported configuration.

### 20.2 Time, scheduling and deterministic boundary control

Distinguish physical execution time, the time supplied to the UI session, and the opportunities at which the runtime may process work. These may coincide in a native Host but need not do so in a test or virtual environment. A monotonic session clock must retain its applicable semantics; pausing or advancing virtual time is not permission to move an active monotonic clock backwards. Clock, timer scheduling, wake delivery and execution binding must agree on the relevant time domain and progress obligations. An independent device completion may originate outside that domain; define correlation where required rather than assuming all timestamps are directly comparable.

Preserve externally coordinated serialized opportunities, non-reentrant wake notification, canonical wake reasons, bounded admission and one-shot handoff semantics. Audit whether runtime-owned timers, animation/update logic (where applicable), retry and timeout paths use supplied dependencies rather than implicit system clocks or autonomous execution. Controlled fixtures should be able to defer completion, advance supplied time and provide opportunities without granting direct mutation authority or requiring a busy polling loop. This does not require that a suspended session accept unbounded input, stop external devices, or make progress despite every form of backpressure.

Determinism is scoped: controlling facts at GiftUI boundaries may establish repeatable logical outcomes for an identified initial state, configuration and event sequence. It does not establish deterministic arbitrary client code, foreign drivers, network I/O, random sources or concurrency. Record/replay, pause/step controls, snapshot/restore and time-travel semantics remain unselected Future Work. In particular, replay of an already admitted one-shot fact must not be confused with replay of a test scenario in a fresh session.

### 20.3 Target identity, capabilities and fidelity

Keep three conceptually distinct projections (not mandatory new types):

- **Execution environment facts:** actual architecture, compiler/build profile, available host memory, executor and physical services used to run the session.
- **Target model facts:** properties of the configuration under investigation, such as logical extent, encoding, memory limits, transfer constraints and device behavior assumptions.
- **Effective session capabilities:** features actually provided by the assembled compatible stack, resolved through the applicable capability owner (§9.4).

Neither desktop capabilities nor target declarations alone establish effective session capabilities. A virtual implementation must satisfy the obligations it claims; report unsupported, approximate or unknown behavior explicitly rather than overriding the resolver to advertise desired target features. Keep fidelity/coverage metadata distinct from the application-facing capability vocabulary, operational health and support status. Do not require a generalized target-description registry, runtime reflection or a new resolver.

Possible observation levels include logical preview, target representation (extent, encoding, quantization), modeled device behavior (readiness, latency, partial update and failure), and connected or hybrid validation. These are illustrative evidence distinctions, not an ordered certification scheme: a fixture may model one dimension closely and omit another. Match observations to the claimed boundary. Preserve the distinctions in §8.3 between logical acceptance, buffer release, transfer, physical update and readiness; do not force all endpoints to expose every observation or collapse distinct events into a synchronous completion. Simulated input uses ordinary admission and presentation provenance (§19), including unknown/stale presentation rejection and cancellation. Future semantic activation is a separate contract, not a way to bypass existing pointer safety.

### 20.4 Static/Dynamic execution and resource evidence

A desktop Dynamic runtime with modeled target constraints can establish useful logical evidence, but cannot establish Static profile guarantees or embedded binary footprint. A desktop build of applicable Static algorithms may exercise bounded storage and behavior without reproducing target ABI, compiler restrictions or timing. Target-binary emulation and hardware-assisted execution are other possible approaches; none is selected. Keep runtime profile, presentation realization, target configuration and actual execution environment conceptually independent where supported; compatibility validation must reject unsupported combinations. Do not require every combination to compile or introduce Dynamic mechanisms into Static composition.

Retain §9.5's inspectable composition principle: obtain available configuration and resource facts without activating unavailable hardware where feasible, including through build-time artifacts. Associate facts with the actual component/configuration, build, workload, scope and provenance. Keep declared, derived, estimated, measured and unknown facts distinct; a model's budget is not a measurement, and host measurements are not target measurements. Opaque foreign driver costs remain unknown unless established. Shared resources, adaptation overhead and lifetime overlap remain subject to §§9.5–9.7. No new resource-accounting engine, cost model, descriptor format or quantitative acceptance thresholds are required for Host delivery.

### 20.5 Observation, session ownership and tooling independence

Prefer observation at semantic boundaries over access to implementation internals. Potential later tooling may observe admitted facts, update opportunities, logical geometry or semantic results, render output, presentation transitions, resource facts and diagnostics. The appropriate public observation projection, identity, ordering, lifetime and cost require review by the respective contract owners. Do not assume a retained semantic tree exists or require one for tooling. Recording endpoints and focused fixtures provide immediate evidence; richer instrumentation may be optional or build-specific and must not impose mandatory allocations, unbounded buffers or production hot-path overhead on Static. Observation must not change admission, resource retirement or execution authority. Where observations are incomplete, state their scope rather than infer hidden state.

Preserve the application/launcher distinction (§18): a client UI should be usable by an authorized external composition root without copying native startup or accessing private internals. Scope registrations, state, callbacks, input routing and resource access to the relevant owner/session; avoid unnecessary process-global Host assumptions. A containing tool must be able to retire a session without necessarily terminating its process or releasing unrelated resources. Sequential isolation is the immediate testable concern; concurrent sessions, hot replacement, dynamic loading, isolated processes and stable tooling ABI are future packaging/lifecycle decisions, not current guarantees. Existing external state and retirement obligations remain applicable.

### 20.6 Boundary probes and evidence strategy

Reuse and refine existing probes (§§10.1, 14.1, 18.10, 19.8) rather than build Simulator infrastructure. These exercises have independent value for current Maintainer, Hardware Integrator, Hobbyist, Indie and Commercial roles (§11).

| Candidate probe | Observable evidence / failure signal |
| --- | --- |
| Controlled clock and manually provided opportunities | Identified UI timer/update behavior follows supplied time and authorized opportunities; detect hidden system clock or autonomous progress. Preserve applicable wake and admission obligations. |
| Recording or delayed presentation | Same portable UI uses a substituted endpoint; delayed readiness/completion and failure do not cause premature reuse, lost admitted facts or false physical-update claims. |
| Scripted normalized input | Same public ingress and provenance rules apply; stale/unknown presentation and invalid sequences are rejected or cancelled as required. |
| Different execution and target facts | Effective capabilities come from the validated assembly, not the containing desktop; unavailable features are not falsely advertised. |
| Off-board configuration inspection | Available facts can be obtained without activating absent devices; unsupported or opaque costs remain explicitly incomplete. |
| External launcher and sequential session retirement | Portable application logic survives alternative composition; failed activation and stale callbacks do not affect unrelated resources or a fresh session. |
| Profile-sensitive fixture | Compare equivalent logical outcomes where supported, and separately record profile/build-specific resource and compilation evidence. No target conformance inference from desktop execution. |
| Optional boundary recording | Useful logical observations are available without privileged mutation or mandatory production instrumentation; distinguish actual observation points and missing evidence. |

These are candidate refinements to current validation work, not a new mandatory platform or Simulator acceptance suite. Select the minimum representative probes during RFC review, reusing established fixtures and retaining approved connected-hardware evidence obligations. Actual external compilation and source audit are still needed to establish feasibility.

### 20.7 Finding register and RFC routing

| ID | Finding / question | Disposition | Existing decisions |
| --- | --- | --- | --- |
| T-67 | Virtual/hybrid substitution through ordinary composition boundaries | Preserve now; Simulator-specific assembly deferred | H-01–04, H-06, H-17; T-54–56 |
| T-68 | Explicit time domains and externally controlled opportunities | Audit dependencies and clarify current guarantees; advanced time control deferred | H-07–08, H-12–14; T-54–55 |
| T-69 | Execution facts versus target model and effective capabilities | Preserve separation and truthful validation; target model tooling deferred | H-09–11, H-15; T-54 |
| T-70 | Boundary-level fidelity, input and independent presentation progress | Reuse existing semantics and test fixtures; device models deferred | H-05–08, H-12, H-14; T-59, T-65 |
| T-71 | Pre-activation resource facts and profile-specific evidence | Preserve §9.5; resource models and target execution approaches deferred | H-10–12, H-18 |
| T-72 | Optional observation and scoped reproducibility | Clarify observable boundaries; inspector and replay infrastructure deferred | H-07–08, H-12, H-18; T-55 |
| T-73 | External launcher and session isolation | Reuse §18 probes; concurrent sessions and loading mechanisms deferred | H-03, H-08, H-12, H-17–18; T-56 |

The findings refine existing decision clusters rather than create a separate mandatory Simulator RFC or new role requirements. Prioritize avoiding hidden execution/time coupling, false capability inheritance and unnecessary global lifecycle assumptions. Preserve inspectable composition, independent substitution and optional observations without prescribing future tooling representations. Route actual incompatibilities through the appropriate existing contract owners; approved specifications remain authoritative pending explicit amendments.

### 20.8 Assessment and deferred work

The preferred Host direction appears compatible with a future Simulator developer at the conceptual level. Its strongest property is that virtual dependencies can potentially be ordinary implementations of the same focused contracts as physical dependencies. This remains a hypothesis until the public boundaries, actual execution paths and profile constraints are audited and exercised. No simulator-specific requirement, implementation, hardware fidelity claim, support commitment, new numerical budget or accepted architecture decision follows from this review.

Keep the Simulator product, virtual-device catalogue, processor/peripheral emulation, dynamic loading and tooling ABI, generalized concurrent sessions, inspector UI, semantic accessibility tooling, record/replay, snapshots, detailed resource and timing models, and fidelity guarantees in Future Work. A later dedicated discovery must choose the intended fidelity, target execution model, packaging/isolation and tooling interfaces before introducing the Simulator Developer role explicitly. The present objective is to avoid unnecessary architectural foreclosure, not to pre-design that product.
## 21. External development, simulation and testing infrastructure — architectural sensitivity review

This review extends §§18–20 from the perspective of existing embedded development workflows and external tooling consumers. It is a discussion-derived architectural stress test, not a new supported role, IDE integration proposal, source audit or commitment to deliver a Simulator. The reference configurations (§7), role matrix (§11) and delivery boundary (§13) remain unchanged. Its central hypothesis is that GiftUI should be both independently simulatable and embeddable within someone else's simulation and testing environment.

### 21.1 External ecosystem observations

The following observations summarize the preceding ecosystem discussion. They describe patterns in other products, not verified GiftUI compatibility or an exhaustive current feature inventory.

| Ecosystem | Relevant workflow pattern | Implication for GiftUI |
| --- | --- | --- |
| LVGL | Native PC/SDL execution of portable UI code; desktop debugging; scripted input and image-based regression fixtures | Keep desktop execution independent of a specific IDE; allow reproducible off-board tests. |
| TouchGFX | PC Simulator alongside target builds; Designer, desktop debugger and command-line workflows | Separate application definition from target-specific build and launch configuration. |
| Qt for MCUs | Desktop development kits and preview; Squish MCU testing through device-side integration, with image/OCR-based observations | Test intent can be shared between desktop and connected devices without requiring identical observation mechanisms or object introspection. |
| Slint | Editor live preview and development-specific UI loading | Development-only execution mechanisms need not become mandatory production runtime mechanisms. |
| PlatformIO | Native and embedded test environments, build/run automation and CI | External runners should be able to own test orchestration and consume scoped results. |
| Zephyr Twister and native_sim | Configuration matrices, native execution of Zephyr applications, simulated time and automated test orchestration | A containing RTOS simulator may own execution, time and peripheral models for the entire application. |
| Renode / QEMU | System or processor/peripheral simulation for supported targets | A compatible GiftUI build may run within an externally owned simulation; do not assume target or peripheral coverage. |
| Robot Framework / GDB / LLDB | Scenario automation and ordinary debugging | Prefer conventional build/run/debug integration and focused automation seams over a proprietary debugger. |

External reading entry points (official documentation; retained for subsequent qualification, not a fresh verification of individual features in this revision): [LVGL documentation](https://docs.lvgl.io/), [TouchGFX documentation](https://support.touchgfx.com/docs/), [Qt for MCUs](https://doc.qt.io/QtForMCUs/), [Squish documentation](https://doc.qt.io/squish/), [Slint documentation](https://docs.slint.dev/), [PlatformIO unit testing](https://docs.platformio.org/en/latest/advanced/unit-testing/index.html), [Zephyr native_sim](https://docs.zephyrproject.org/latest/boards/native/native_sim/doc/index.html), [Zephyr Twister](https://docs.zephyrproject.org/latest/develop/test/twister.html), [Renode documentation](https://renode.readthedocs.io/), [QEMU documentation](https://www.qemu.org/docs/master/), [Robot Framework](https://robotframework.org/).

In particular, native_sim is an interesting candidate for exercising UI with the rest of a Zephyr application rather than moving all business logic into a GiftUI-owned simulator. Actual Embedded Swift compilation, bridge/link compatibility, display/input bindings and execution semantics must be qualified. Neither a native build nor a processor emulator automatically provides physical display fidelity or target resource evidence (§20.4).

### 21.2 Distinct development and validation contexts

| Context | Unit under execution | Primary purpose / evidence |
| --- | --- | --- |
| UI Preview | View or screen with supplied state and configuration | Fast visual iteration; scoped logical or raster evidence. |
| Application Simulator | Client application with virtual or hybrid dependencies | Interaction and application behavior off-board. |
| External System Simulation | Application or firmware within an external execution environment | Integration with modeled RTOS, peripherals and other application subsystems. |
| Headless Test Execution | Selected component, stack or application without an interactive window | Repeatable contract, logical or raster regression evidence. |
| Connected Hardware Testing | Application on a physical device | Scoped target behavior, transport, timing and physical evidence. |

These are overlapping workflow contexts, not runtime profiles, a mandatory progression or five Host types. A preview may omit business logic; full application simulation should preserve relevant application behavior. Headless tests can run on several execution environments. A single application definition should be reusable where supported, with explicit substitutions and limitations. Hot reload, dynamic code loading and IDE-specific preview APIs remain separate future decisions.

### 21.3 Ownership and integration boundaries

Conceptual attachment model (not a required protocol or module graph):

```text
IDE / CLI / CI / external test runner
               |
     optional tooling adapters
               |
  external composition / execution environment
  (desktop, RTOS simulator, physical device)
               |
    GiftUI Host + focused subsystem contracts
               |
        Runtime / portable application
```

The Host coordinates the compatible stack and its lifecycle. The containing environment owns its process, scheduler, build, application-level orchestration and unrelated resources unless explicitly delegated. Tooling adapters translate available control and observation contracts into the external tool's vocabulary. IDEs and runners own invocation, scenario execution and result presentation. Observations may originate in individual subsystems rather than pass through the Host. Preserve §18 session ownership and §20.5 observation independence.

An IDE plugin should be a consumer of a suitable runner or adapter, not a prerequisite for executing GiftUI. Conversely, a GiftUI standalone simulator must not be a prerequisite for integration into an external simulator. Standard debugging and command-line execution should remain possible where supported. Avoid IDE-specific types, transport protocols or dependencies in portable contracts. No common tooling service, RPC server, plugin SDK or stable tooling ABI is required now.

### 21.4 Execution, headless composition and test synchronization

**External authority.** Reuse §§6.2, 8.3, 18 and 20.2: externally supplied execution opportunities, session time and wake integration must not silently introduce a second scheduler or a conflicting clock. Preserve serialization, bounded admission and retirement obligations. A test runner may control only operations for which it has authority; it must not bypass ordinary state transitions.

**Headless composition.** Treat absence of an interactive window as a composition property, not a special runtime profile. A recording presentation endpoint, offscreen raster endpoint or physical endpoint may provide different observation boundaries. Do not require each backend to provide a framebuffer, or a recording endpoint to claim raster or physical equivalence. Validate effective capabilities against actual components and label omissions or approximations (§§9.4, 20.3). A minimal headless configuration is a candidate boundary probe, not a new supported Host.

**Synchronization.** Automated tests should be able to identify relevant semantic completion rather than rely on arbitrary wall-clock sleeps. Preserve existing SPEC-009/014/015 distinctions and the ownership of each event; do not infer an atomic input-to-display transaction or universal one-to-one correlation between input and frame.

| Observation boundary | Example use | Limitation |
| --- | --- | --- |
| Input admission / disposition | Establish whether a scripted fact was accepted | Does not prove application state changed. |
| Application outcome or update boundary | Assert a state transition through an appropriate observation | Does not prove a frame was prepared or visible. |
| Preparation / handoff disposition | Check relevant frame acceptance or abort behavior | Does not imply resource release or physical update. |
| Raster result | Compare a named completed raster observation | Does not prove physical display equivalence. |
| Resource release, transfer completion, physical update, readiness | Check the applicable presentation and device obligations separately | Not interchangeable; some observations may be unavailable. |

A test may need to correlate observations to the same session, operation or frame where the owning contracts provide identity. Define required ordering, failure, cancellation, bounded wait and unavailable evidence explicitly during later test-contract design. Do not invent global frame IDs or a universal `waitUntilIdle()` now; continuously updating applications may never become idle. Existing lifecycle boundaries are a useful foundation, not proof that all test synchronization signals are already publicly exposed.

### 21.5 Optional observations and connected-device testing

Extend §20.5 with external test consumers in mind. Candidate projections include logical geometry, semantic outcomes, normalized render operations, raster output, admitted input facts, presentation dispositions, diagnostics and resource evidence. The responsible contract owner determines availability, identity, lifetime, completeness and cost. A view inspector or semantic tree is not an obligatory runtime representation. Do not introduce mandatory retention, allocation, copying, buffering or instrumentation in Static for future tools. Build-specific instrumentation may be evaluated subject to compiler and linked-resource evidence (§12); it must not alter production semantics or weaken authority.

A future connected-device adapter could expose a bounded subset of ordinary input, diagnostics and observation facilities over a selected transport (e.g. UART, USB or network). The runner can reuse scenario intent across desktop and device while selecting evidence appropriate to each environment. A remote screenshot may describe an intermediate raster rather than actual visible pixels; report provenance. Test injection must pass ordinary input admission, eligibility, cancellation and presentation-provenance rules (§19). Do not expose arbitrary mutation of private state or bypass resource retirement. Transport authentication, authorization, bounded queues, failure handling and isolation from production builds require dedicated design before deployment. No remote-control service or on-device test adapter is mandated for initial delivery.

### 21.6 Build and tooling interoperability

Extend §12 and §18.3 by distinguishing the following concepts without prescribing new Swift types or manifest formats:

| Concept | Responsibility |
| --- | --- |
| Host Preset | Curated supported defaults, compatibility constraints and evidence scope. |
| Host Composition | Concrete assembly and ownership of components. |
| Build Integration | Compiler/linker settings, dependency acquisition, foreign bridges and generated artifacts. |
| Launch Configuration | Startup, debugger attachment and execution environment. |
| Test Configuration | Fixtures, observation boundaries, workload, expected results and evidence scope. |

An existing firmware project should be able to remain the final build and composition root. SwiftPM may be the current distribution mechanism without requiring every client to adopt its executable lifecycle. Qualify actual source/build/link compatibility for selected targets; CMake, west, PlatformIO, Make and vendor systems are potential integrations, not promised support. Preserve target and build identity in evidence (§10.2), and avoid equating a desktop build with target compiler/ABI or resource guarantees. The initial RFC should investigate actual dependency and startup coupling, not design a universal build system.

### 21.7 Role coverage and delivery disposition

| Existing role | Additional rationale |
| --- | --- |
| GiftUI Maintainer | Reproducible external checks and regression matrices. |
| Hobbyist / Experimenter | Off-board execution in familiar development tools. |
| Indie Developer — Known Hardware | Preview and validation without continuous access to a board. |
| Commercial Application Developer | Integration into established build, CI, QA and connected-test workflows. |
| Hardware Integrator / Platform Porter | Driver substitution and external simulation with scoped evidence. |
| Hardware Vendor | Reproducible examples and integration configurations with explicit support ownership. |
| Community Contributor | Off-board checks without private infrastructure. |

These are additional rationales for existing role needs, not changes to the role requirements or acceptance criteria in §11. Do not introduce IDE Integration Developer, QA Tooling Developer or Simulator Developer as supported roles now.

**Preserve now:** tooling-independent Host; externally composable execution and time; application/launcher separation; no unnecessary window dependency; meaningful lifecycle boundaries; optional observation without privileged mutation; conceptual separation of composition from build orchestration; bounded Static costs and truthful evidence.

**Investigate during RFC preparation:** actual headless and external harness feasibility, observation and synchronization gaps, build/link coupling, and a candidate native_sim integration if useful to discriminate architectural alternatives. Reuse the minimum existing probes before authorizing additional work.

**Future Work:** standalone Simulator, IDE extensions, Preview and hot reload, external emulator integrations, remote hardware automation, UI inspector, Accessibility tooling, record/replay, snapshot tooling, tooling protocols/ABI, external profilers and detailed fidelity/resource models. No new supported target, test farm, quantitative threshold or product commitment is established.

### 21.8 Candidate boundary probes

| Candidate probe | Evidence / failure signal |
| --- | --- |
| Headless external harness | Construct, execute and retire a portable application without interactive window ownership; detect hidden window/global dependencies. |
| Controlled execution | Supply time and execution opportunities from a containing runner; detect unauthorized progress or conflicting wake ownership. |
| Presentation synchronization | Observe the relevant handoff/raster/completion boundary under delayed or failed presentation without arbitrary sleeps; preserve abort and resource obligations. |
| Optional recording | Obtain scoped logical or raster evidence through appropriate public seams without required production instrumentation. |
| Alternative build root | Qualify a representative external consumer build/link/startup path; identify SwiftPM, toolchain or bridge coupling rather than assume portability. |
| Connected test attachment (later feasibility) | Exercise ordinary input and available observations through a bounded adapter without modifying Core or claiming physical equivalence from intermediate output. |

These refine §§10, 14, 18.10, 19.8 and 20.6. They are not all mandatory experiments. Prefer existing fixtures and combine probes when they test the same assumption. External simulator and hardware tests require separate authorization and compatibility evidence; this review has not executed them.

### 21.9 Finding register and RFC routing

| ID | Finding / question | Disposition | Existing decisions |
| --- | --- | --- | --- |
| T-74 | External simulation and tooling independence | Preserve ordinary integration seams; external simulator products deferred | H-01–03, H-07, H-13, H-17–18; T-67–68, T-73 |
| T-75 | Headless composition and distinct preview/application contexts | Clarify window independence; probe representative assembly; preview product deferred | H-02–06, H-12, H-18; T-67, T-70 |
| T-76 | Test synchronization at semantic boundaries | Review existing observable transitions and gaps; universal automation API deferred | H-07–08, H-12, H-14; T-68, T-70, T-72 |
| T-77 | Optional tooling observations and connected test attachment | Preserve focused observation and input authority; remote transport and inspector deferred | H-03, H-07–08, H-10, H-12, H-18; T-65, T-71–72 |
| T-78 | Composition versus build/launch/test integration | Audit actual build and external startup feasibility; general multi-build support deferred | H-03, H-11, H-13, H-16–18; T-73 |
| T-79 | Shared test intent with environment-specific evidence | Reuse role and validation model; separate native, modeled and physical evidence | H-09–12, H-15, H-18; T-69–72 |

Route these findings through existing decision clusters A, B, E and F (§15.2), with C/D where capability or resource evidence is involved. H-18 remains future work. No separate mandatory tooling RFC follows from this review; later proposals can select concrete development products and their contracts.

### 21.10 Assessment

The Host-as-coordinator direction appears compatible with both GiftUI-owned tooling and externally owned embedded development workflows at the conceptual level. The most significant refinements beyond §20 are headless composition, synchronization through meaningful lifecycle boundaries, build/run/test separation and connected-device testing as a distinct potential consumer. A common Host must not become a tooling orchestrator. The principal unresolved risks are hidden execution or window dependencies, inadequate observable completion, actual external build compatibility and instrumentation costs. This is a discussion-derived review, not a new repository or competitor documentation audit, compilation experiment or conformance claim. Preserve the extension points that have independent value for current roles; defer concrete tooling products until their requirements and evidence are established.


## 22. Compile-time optional observability — candidate mechanism

**Status:** Proposed mechanism for RFC consideration, not an accepted package layout, public API or delivery commitment. This review extends §§9.5, 12, 20.5 and 21.5–21.6.

### 22.1 Problems addressed

Testing, snapshot capture, semantic inspection, diagnostics and future Simulator/IDE tooling may require observations from several runtime subsystems. Requiring these facilities in every build would conflict with bounded Static execution and resource accountability. Maintaining separate instrumented forks would create semantic drift and additional validation obligations. The candidate is additive build-time instrumentation of the same implementation, with explicitly selected observation contracts and independently controlled collection at runtime.

### 22.2 Candidate realization using Swift Package Traits

[SE-0450: Package traits](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0450-swiftpm-package-traits.md) and the [SwiftPM dependency documentation](https://docs.swift.org/swiftpm/documentation/packagemanagerdocs/addingdependencies/) describe conditional compilation, conditional target dependencies, and explicit activation of dependency traits. These provide a concrete mechanism to investigate for GiftUI.

| Candidate element | Intended responsibility |
| --- | --- |
| Optional observation vocabulary (illustratively `GiftUIInspection`) | Public projection models and collection contracts shared by producers and tooling consumers; no dependency on private runtime structures. |
| Subsystem instrumentation | View evaluation, layout, rendering, presentation, input or resource owners populate their own projections when the relevant feature is compiled in. |
| Host integration seam | Make available observation endpoints discoverable and configurable for the concrete composition; do not centralize instrumentation or require a universal inspector. |
| External consumer | Tests, Simulator or external tooling consume the selected projection; out-of-process consumers would require a separately designed transport/schema boundary. |

An illustrative `Inspection` trait could enable conditional dependencies on the vocabulary module and compile observation producers using `#if Inspection`. More granular additive features (e.g. `LayoutInspection`, `FrameTracing`, `ResourceAccounting`) and an aggregate feature may later be useful, but their names, granularity, module boundaries and supported combinations are open. Public tooling consumers must declare their own required products and traits; a trait does not itself export a module or provide an external transport. A dependency edge can be conditional without guaranteeing that its package is never resolved or fetched.

### 22.3 Keep three configuration dimensions separate

| Dimension | Meaning |
| --- | --- |
| Build-time availability | Which observation models, dependencies and producers are compiled into the artifact. |
| Composition-level availability | Which compiled observation endpoints are provided by the actual UI stack and session. |
| Runtime collection | Which available observations are requested, at what boundary, with what lifetime and resource limits. |

These dimensions are distinct from application-facing graphical capabilities (§9.4) and Static/Dynamic runtime profiles. A compiled feature does not establish that a given stack provides complete evidence, nor that collection is active. Host may expose available endpoints without controlling the internals of collection. Observation must not acquire execution authority, alter input admission or presentation completion, or mandate a retained view tree. Snapshot projections may be partial, transient or streamed; their semantics, identity and consistency belong to the respective contract owners.

### 22.4 Constraints and alternatives

- SwiftPM traits are package-scoped and unified across the dependency graph. Separate packages require explicit forwarding where relevant. An indirect dependency may enable instrumentation; an empty trait request on one edge is not a global veto. Do not use traits to select mutually exclusive runtime profiles or per-Host configurations.
- Keep instrumentation additive and optional, preferably disabled by default for the minimal build. Do not hide existing required API behind a new trait. Conditional stored state may change type layout and resource use; evaluate ABI and foreign-bridge implications rather than promise identical binaries.
- Distinguish compiled-out instrumentation from compiled-in but inactive collection. Neither zero overhead nor semantic equivalence is established without evidence. Instrumented measurements must identify their build configuration and observation overhead.
- Preserve build-system-independent observation contracts. External firmware build roots may use equivalent compiler conditions and conditional module/link dependencies, or another suitable integration mechanism. SwiftPM traits alone do not establish Zephyr/CMake or Embedded Swift compatibility.
- Compare with focused recording endpoints already available through ordinary composition, explicit instrumented products/adapters, and equivalent build flags. Prefer the least intrusive mechanism that meets the selected observation requirements.

### 22.5 Role rationale and candidate evidence

This mechanism could support Maintainer and Community Contributor regression checks, Hobbyist and Indie Developer off-board testing, Commercial Application Developer reproducible diagnostic builds, and Hardware Integrator/Platform Porter scoped evidence from substituted components. Future Simulator and IDE consumers may use the same projections without becoming supported roles or changing §11 acceptance criteria.

| Candidate probe | Evidence / failure signal |
| --- | --- |
| Minimal versus instrumented build | Compile and link representative configurations; inspect linked symbols, dependencies, RAM/flash and relevant execution costs; detect unintended instrumentation in the minimal artifact. |
| Producer/consumer integration | Enable a focused observation, obtain a scoped snapshot from an external test target, and verify that disabled builds compile without the optional vocabulary dependency edge. |
| Graph and package isolation | Verify explicit trait forwarding, indirect activation and supported additive combinations; detect accidental dependence on another consumer's trait selection. |
| Semantic equivalence and bounds | Compare ordinary results and lifecycle invariants with instrumentation absent, inactive and active; characterize overflow, copying, retention and measurement effects. |
| External build root | Qualify equivalent feature selection and linkage for a representative Zephyr/Embedded Swift configuration before claiming portability. |

These are candidate feasibility probes, not new mandatory acceptance tests or numerical budgets. Start with a narrow existing observation boundary rather than implementing a complete inspector.

### 22.6 Finding register and disposition

| ID | Finding / question | Disposition | Existing decisions |
| --- | --- | --- | --- |
| T-80 | Compile-time optional observability using additive package traits | Evaluate as a candidate mechanism for T-71, T-77 and T-78; preserve tooling-independent contracts and bounded minimal builds | H-10, H-11, H-12, H-13, H-18 |

Preserve now the separation between observation contracts, subsystem-owned producers, Host composition and build configuration. Investigate trait feasibility only where it helps resolve an RFC question or demonstrate a narrow integration seam. Detailed inspection schemas, comprehensive instrumentation, remote protocols, Simulator and IDE tooling remain Future Work. This finding is based on the discussion and published SwiftPM documentation; no GiftUI manifest audit, compiler experiment, binary measurement or compatibility claim has been made.
## 23. Application and graphics resources — Host architectural sensitivity review

**Status:** Supplementary discovery; proposed Host guardrails and candidate evidence only. Resource-subsystem design is explicitly Future Work. This review extends §§3.1, 4.7, 8.1–8.5, 9, 12, 17 and 18; it neither replaces SPEC-005 nor authorizes additional asset types, resource APIs or delivery targets.

### 23.1 Established foundation and scope of evidence

The supplementary resource review of `main` (2026-11-27, specification-level inspection; no pinned commit or implementation audit) identifies SPEC-005 as an existing vertical resource-integration case. The original baseline and status claims in §1.2 remain unchanged.

- `GiftUITextResources` owns nominal identities, canonical metrics, raster views, validation and borrowing semantics, but no concrete assets, registry, discovery, cache or Host selection policy. Concrete packages own immutable data and conforming views. Layout, render and raster consumers use the same exact contract.
- `FontResourceID` binds the canonical catalogue and payload digests. A target can omit unselected payloads while retaining catalogue metadata and identity. The reference bitmap and outline representations illustrate target-specific packaging without changing logical glyph selection or geometry.
- Build tooling validates all catalogued payloads; assembly validates the chosen immutable package and required representation before consumers receive access. The MVP selects exactly one package and one realization. Host owns the selected package until the last consumer is torn down. Live replacement is outside MVP.
- SPEC-007/008 preserve canonical glyph choice and position; SPEC-014 resolves the selected raster data synchronously within the offer, without reshaping or retaining borrowed pointers. Derived caches are backend-owned and must own retained bytes. SPEC-013 separates resource cost from profile-owned storage; SPEC-015 joins the exact resource package with runtime and endpoint compatibility.
- Portable application declarations do not select physical font packages. Resource interfaces use `package` visibility; independent external provision is therefore an investigation, not an established public extension point. A general application asset declaration, catalogue, localization, image provisioning or loading contract was not established by the reviewed specifications.

This existing case is sufficient to investigate Host boundaries without implementing a new resource subsystem.

### 23.2 External ecosystem observations and their Host implications

The following summarizes the preceding competitor discussion, not a new version-pinned audit or a claim that every configuration supports every option. The linked official documentation entry points are provided for later verification of particular mechanisms.

| Ecosystem | Observed approach | Host-relevant implication |
| --- | --- | --- |
| LVGL | Compiled image data or file sources, pluggable filesystem drivers and image decoders | Resource provision and platform storage access can be separate from rendering; do not mandate a GiftUI-owned filesystem. |
| TouchGFX | Generated bitmap/text/font catalogues, explicit initialization, platform readers and caches for external storage | Prepared resource dependencies and access prerequisites can be bound during product assembly; storage and resident data are different concerns. |
| Qt for MCUs | Project-level asset compilation and configuration of representation, storage sections, caching and selected independent resource delivery | Resource preparation and placement policy can belong to product configuration rather than portable UI or Host implementation. Separate deployment is a future compatibility pressure, not a current requirement. |
| Slint | Declarative resource references and compiler-selected embedding or software-renderer preparation | Developer-facing declarations need not prescribe delivery strategy; build tooling need not exist inside runtime. |

Reference entry points: [LVGL documentation](https://docs.lvgl.io/), [TouchGFX documentation](https://support.touchgfx.com/docs/), [TouchGFX unmapped font storage example](https://support.touchgfx.com/4.22/docs/development/scenarios/fonts-in-unmapped-flash), [Qt for MCUs documentation](https://doc.qt.io/QtForMCUs/), [Slint documentation](https://docs.slint.dev/). These observations are design pressures, not requirements to reproduce competitor APIs, tools or storage models. No competitor implementation or performance comparison is established here.

### 23.3 Preserve semantic ownership and independent provisioning

For Host design, distinguish application assets (e.g. images, localized strings and user-selected fonts), graphics resources (e.g. glyph metrics and raster data), execution resources (buffers, workspace and caches), and platform access resources (memory domains, storage readers and buses). These categories may overlap in a concrete implementation; they do not imply four packages or a common `Resource` protocol.

Treat provisioning as an explicit dimension of controlled composition: a concrete resource dependency is supplied to its semantic consumer through that consumer's contract. The product composition root may choose defaults, override them where supported, and supply existing initialized dependencies. Host coordinates the applicable joins, activation prerequisites and retirement obligations. It does not declare application assets, compile them, choose translations, decode files, or own a universal resolver. A Host family must not be specialized merely by the identity or storage location of an otherwise compatible resource.

Preserve the separation between declaration, build preparation/delivery, product selection/binding and semantic consumption. The current exact text package is the initial case; no common resource-provider protocol, generic registry, extensible role graph or new mandatory generic parameter is required. A fixed typed composition for the initial scope is acceptable if its boundaries do not elevate the one-text-package restriction into a universal Host invariant. Future multi-source composition and namespace semantics belong to the future resource design.

### 23.4 Product policy, selection and representation

Resource representation, persistent location, residency, allocation domain, delivery and selection policy are potentially independent product decisions. For example, an asset may be stored in external Flash and staged into bounded RAM, or be directly accessible in mapped memory. Its semantic identity need not be a file path or address. Preserve the existing exact font identity and canonical geometry rules; do not impose that digest scheme on unrelated future asset types.

Distinguish build-time availability (linked/generated data and providers), composition-time selection (compatible concrete dependency), session scope (granted access for a particular session), and runtime resolution (future semantic selection by language/theme/state). Current text contracts cover the first two and fix the selection for the runtime lifetime. The remaining dimensions are future design pressures, not current configuration fields. SwiftPM traits may affect build availability but are not per-session resource selectors; do not make SwiftPM, Bundle or filesystem semantics prerequisites for the generic Host.

Do not require a universal resource policy type. Where a component needs a placement or readiness policy, its owner should interpret it; the product composition root supplies applicable choices, and Host reconciles exposed compatibility and lifecycle facts. Preserve a path from preset defaults to custom composition (§12.1) without promising arbitrary overrides or verified support for all combinations.

### 23.5 Ownership, readiness and independent progress

Apply the existing owned/borrowed/shared-managed arrangements (§8.1) to future asset access without weakening SPEC-005's current Host-owned immutable package lifetime. An existing product may own storage, initialize a reader or arbitrate shared SPI access; access authority is not ownership of the underlying device or bytes. Any change to the established text-package ownership contract requires explicit coordinated review.

Do not equate catalogue presence, source availability, compatibility, memory residency and readiness for consumption. Initial text-resource validation and readiness remain mandatory before activation. For future resource families, the semantic owner must define whether readiness is an activation prerequisite or a later condition. Host must not imply that every optional asset is physically resident simply because the composition is valid.

Future preparation/loading may progress independently of frames and may require cancellation, wake/invalidation and lifetime coordination. Preserve existing execution/retirement boundaries and the synchronous offer contract; future asynchronous preparation can supply ready data without extending a synchronous borrow. No async loader, resource state machine, live update mechanism or new frame protocol is proposed here. Independently deployed resource data is a future scenario; current immutable resource identities and compatibility evidence must not be bypassed by replacing bytes.

### 23.6 Compatibility, diagnostics and cost evidence

Host coordinates applicable validation gates and reports composition failures; specialized owners validate their own content and consumption contracts. For the initial text case preserve SPEC-005/014/015 ordering, failure outcomes and no exposure before successful validation. Do not put asset-format knowledge into a generic Host validator. Whether a future resource is mandatory, optional or substitutable requires a semantic contract, not a blanket Host fallback policy.

Keep application-facing capabilities distinct from particular asset availability, resource constraints, selection policy and operational health (§9.4). Support for an image operation, presence of an image, RAM needed to decode it and a temporarily unavailable storage device are different facts. Do not use the capability snapshot as an asset catalogue.

For future evidence, distinguish persistent storage, resident memory, peak preparation workspace, transfer work and derived cache cost. Existing evidence should identify the selected package/representation and scope of measurements; unknown costs remain unknown. Build-side resource metadata can support reproducibility and tooling without requiring a runtime registry or new numerical approval thresholds. Preserve Static guarantees and account for the cost of any added integration seam. Application-aware asset compilation and optimization are valuable future directions, not Host deliverables.

### 23.7 Role and integration sensitivity

| Existing role or scenario | Host-side pressure to preserve |
| --- | --- |
| Maintainer / Community Contributor | A compatible independently supplied dependency need not modify Core; investigate minimal external contract visibility and preserve bounded support. |
| Hobbyist / Indie Developer | Defaults remain easy to use; custom composition can replace an admitted dependency without creating a new Host family. |
| Commercial Application Developer | Composition identity, selected resource evidence, reproducible inputs and actionable validation; no implicit promise of independent updates. |
| Hardware Integrator / Platform Porter / Component or Board Vendor | Existing readers, storage and optimized resource representations can be reused through focused contracts, with explicit authority and support scope. |
| Existing Product Integrator | Avoid mandatory duplicate storage, initialization or exclusive ownership; coexistence uses granted access and scoped teardown. |
| QA / future Simulator and tooling consumers | Resource dependencies can be controlled in fixtures; evidence identifies resource identity and configuration. No new role or simulator obligation. |

These are refinements of §11 and §18, not new role acceptance criteria. A new project can use preset defaults; existing products may supply dependencies; off-board fixtures can use compatible prepared data. Mixed-framework and shared-storage scenarios remain subject to explicit authority and applicable lifetime contracts.

### 23.8 Candidate boundary probes using existing text resources

| Probe | Evidence / failure signal |
| --- | --- |
| External concrete font package (B3) | Compile an independent consumer/contributor against the minimal supported surface; identify package-visibility or dependency-closure blockers without exporting unrelated internals. |
| Same Host family, different compatible package | Construct separate immutable compositions, subject to existing reference identity restrictions; detect concrete package coupling. Use a non-reference fixture or obtain an explicit contract amendment if needed. |
| Same catalogue, different admitted realization | Verify the existing target-specific selection and omitted-payload behavior; no new target or representation required. |
| Invalid composition | Reject mismatched or unavailable selected data before consumer activation, preserving existing diagnostic precedence and teardown obligations. |
| Preset/custom and sequential composition | Exercise supported selection paths and retirement; detect accidental global coupling or stale identity without requiring concurrent sessions or hot replacement. |
| Minimal Static build | Where wiring changes, inspect linked dependencies and existing resource evidence; detect a newly mandatory registry, heap use or unused provider. |

Prefer the first, second and negative-composition probes only if needed to resolve actual Host RFC questions; reuse existing tests and evidence where sufficient. These are candidate refinements of §14.1 and B3, not extra mandatory acceptance gates, new budgets or promises to implement custom fonts now. No probe has been executed in this review.

### 23.9 Finding register and RFC routing

| ID | Finding / question | Disposition | Existing decisions / clusters |
| --- | --- | --- | --- |
| T-81 | Explicit resource provisioning and semantic ownership | Preserve as a composition boundary; use existing text contracts; investigate concrete coupling only where necessary | H-01–03, H-14, H-17; A/E |
| T-82 | Product policy and separate selection phases | Preserve separation of build, composition and future session/runtime decisions; no universal policy or resolver now | H-02, H-10–11, H-13; A/D/E |
| T-83 | External access, readiness and lifetime | Reuse existing ownership and retirement model; retain exact current text guarantees; future loading contracts deferred | H-07–08, H-14; B/E |
| T-84 | Delegated validation and asset availability | Preserve specialized validators and ordered composition gates; distinguish asset facts from capabilities | H-09, H-15; C |
| T-85 | External provision feasibility | Route package visibility and independent composition questions through B3 and existing boundary probes | H-03, H-12–14, H-17; A/E/F |
| T-86 | Resource identity, placement and scoped evidence | Preserve exact current identity and separate storage/residency evidence; defer new cost tooling | H-10–12, H-16; D/E/F/G |

### 23.10 Scope and assessment

The preferred Host-as-coordinator direction remains viable as a hypothesis. No new architectural subsystem is needed to preserve these boundaries. General resource declarations, multi-package catalogues and namespaces, image/icon/localization APIs, asset compilers, runtime resolution/loading/cache frameworks, independent resource deployment/update mechanisms, detailed resource-policy schemas and device-resident asset management remain Future Work for separate discovery. The Host RFC should preserve extension paths and resolve concrete integration blockers, not design those systems in advance. Existing normative specifications remain authoritative until explicitly amended.

Supplementary GiftUI references: [SPEC-005](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-005-text-resources.md), [SPEC-007](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-007-layout.md), [SPEC-008](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-008-rendering.md), [SPEC-013](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-013-runtime-profiles.md), [SPEC-014](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-014-backend-integration.md), [SPEC-015](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-015-host-configuration.md).

## 24. Runtime and platform resource provisioning — Host architectural sensitivity review

This review concerns operational resources consumed by the UI stack, not application assets (§23). It expands the existing ownership, resource suitability, lifecycle and accountability principles (§2, §3.9, §9.5, §18, §19.5) into a focused investigation. Sections 24.1–24.10 record the initial discussion-derived hypotheses; §§24.11–24.18 add selective specification and comparative evidence, scenario cross-checks and proposed boundary probes. No implementation audit or hardware experiment has been performed. They do not replace existing resource guarantees or introduce a new supported subsystem.

### 24.1 Resource domains and responsibility boundaries

| Domain | Examples | Principal Host design pressure |
| --- | --- | --- |
| Memory | Static regions, arenas, pools, heap, stack, scratch storage | Provisioning, alignment, placement, capacity, lifetime and profile guarantees |
| Rendering and presentation | Framebuffers, shadow buffers, command buffers, transfer slots | Reservation, access, retirement and reuse across consumers |
| Execution | Threads, RTOS tasks, executors, work queues | External execution authority, progress and scheduling obligations |
| Timing | Hardware/software timers, clock services | Allocation authority, shared scheduling and cancellation |
| Communication | SPI, I2C, USB, shared buses | External arbitration, transaction boundaries and contention |
| Acceleration | DMA channels, GPU, 2D engines | Access suitability, asynchronous completion and resource release |
| Synchronization | Mutexes, semaphores, event queues | Bounded waiting, context restrictions and ownership |
| Platform handles | File descriptors, windows, display/device handles | Acquisition, borrowing, validity and release |
| Power | Sleep constraints, power domains, device activation | Scoped authority, outstanding work and restoration |
| Persistent storage | Flash partitions, filesystem access, runtime caches | Placement, access policy, sharing and product ownership |

These are investigation categories, not mandatory Host components. Some resources may remain entirely internal to a subsystem or be encapsulated by an existing platform service. Expose resource facts at the composition boundary only when they affect compatibility, external ownership, lifecycle, guarantees or accountability. The common Host should not acquire knowledge of every peripheral or platform allocator.

### 24.2 Provisioning, ownership and authority

Distinguish declaration of need, provision of access, allocation/reservation, ownership, initialization, use, arbitration and release. These may belong to different actors. A provider is not necessarily an owner; a consumer is not necessarily entitled to initialize, reset or destroy a device. Preserve the existing distinction between frame completion and retirement of all consumers.

| Arrangement | Candidate integration | Required boundary behavior |
| --- | --- | --- |
| Host-owned | Preset creates resources and composes the stack | Release acquired resources in dependency-safe order; handle partial activation |
| Externally owned / borrowed | Product supplies memory, initialized driver, executor or device handle | Respect access scope and lifetime; do not destroy or reconfigure without authority |
| Externally managed shared access | Product or OS arbitrates SPI, DMA, execution or another shared service | Respect acquisition/transaction rules; distinguish release of access from destruction of resource |
| Component-private | Backend or service provisions its own implementation storage | Retain local ownership; expose applicable requirements and evidence without exposing internals |

Mixed arrangements are expected within one composition. A preset should provide convenient defaults for new projects without making exclusive platform ownership a general Host assumption. Prefer passing already suitable components or typed resource access through existing contracts rather than requiring a universal resource registry. External arbitration may be supplied through a driver or service adapter; GiftUI need not become the arbiter.

### 24.3 Allocation strategies and lifecycle

Investigate which existing contracts accept caller-provided storage and which allocate internally. Separate mandatory profile guarantees from candidate provisioning mechanisms. Static composition must preserve zero-heap and bounded-storage guarantees; external provision must not conceal heap use within the scope of a claimed guarantee. Dynamic composition must preserve existing bounded heap and accounting obligations; it does not imply unrestricted allocation or mandatory use of the process-global allocator. Custom allocators, arenas or pools are candidates only where supported by concrete requirements and evidence.

Resource suitability includes capacity, alignment, addressability, DMA eligibility, memory domain, coherency, access rights and lifetime. Equal byte counts do not establish substitutability. Some resources may be reserved for a session, others for a transaction or until asynchronous retirement. Keep existing reservation-before-producer and borrowed-stream lifetime rules intact; a future allocation strategy must not silently introduce mid-frame allocation failure where an existing contract promises admission.

Candidate lifecycle to investigate: validate available facts; acquire or bind dependencies; activate; admit work under applicable reservations; stop admission; drain or safely cancel outstanding consumers; release access and destroy only owned resources. On partial startup failure, unwind completed acquisitions without invalidating external dependencies. Rollback must preserve the original failure and report any incomplete cleanup; irreversible hardware effects are not assumed reversible. For shared resources, investigate contention and failure policy at the responsible boundary rather than prescribing one universal blocking or retry strategy.

### 24.4 Resource requirements and evidence across phases

| Phase | Candidate facts and checks |
| --- | --- |
| Configuration | Selected components, declared requirements, supplied capacities, ownership and placement constraints; identify incompatible combinations where facts suffice |
| Build/link | Static regions, linked sections, stack-path evidence, configuration identity and known allocator overhead; distinguish estimates from actual evidence |
| Initialization | Actual availability, access rights, alignment, reservation and readiness; diagnose failed or incomplete acquisition |
| Runtime | Occupancy, peak use, contention, outstanding leases/consumers and actual release; optional future measurements must not be mandatory on constrained targets |

This is a classification of evidence, not a proposed schema or mandatory four-stage API. Reuse the existing SPEC-013/015 ledger obligations summarized in §3.9. Distinguish configured capacity, reserved capacity, observed peak and unknown costs; distinguish stack-attributable and externally shared consumption without double counting. Unknown or foreign allocations must not be interpreted as zero. New measurement infrastructure, automatic estimation and numerical budgets remain deferred; existing guarantees are not deferred by this decision.

### 24.5 Capability resolution and resource availability

A capability describes what the composed stack can provide; a resource describes a means or constraint of its realization. For example, a hardware-accelerated rendering path may require suitable DMA access and memory. Resource availability may inform compatibility validation or capability resolution through the responsible contribution. SPEC-004 already includes host resource policy in the raster capability contributions (§3.9 and preceding capability discussion).

Preserve the existing effective-capability resolution semantics. Do not make the Capability System an allocator, scheduler or resource owner. Distinguish structural support from validated availability and transient contention. Investigate ordering between validation, reservation and effective capability publication where necessary; do not advertise a guarantee that depends on unverified access. Dynamic renegotiation, resource-aware fallback and automatic resource selection require separate future design and must preserve applicable semantics.

### 24.6 Reference configurations and integration sensitivity

| Configuration / scenario | Candidate question |
| --- | --- |
| macOS native application Host | Can a containing application supply its window/presentation integration and execution context without duplicate ownership or global teardown? |
| Linux display Host on Raspberry Pi | Can existing display handles, mapped storage and execution services be reused with explicit access and unmapping authority? |
| Zephyr-based generic embedded Host on nRF52840 | Can statically supplied buffers and existing SPI/DMA/RTOS services satisfy the current bounded contracts without a second platform resource manager? |
| Existing product / dual stack | Can both consumers share an externally arbitrated bus or executor without either Host resetting or destroying shared infrastructure? |
| Hardware Validation Lab | Use materially different storage, transfer, residency and completion models to expose hidden assumptions; additional hardware is not an initial delivery commitment |
| Future Simulator | Can declared target capacity and access constraints be distinguished from actual desktop consumption? No simulator resource model is selected now |

### 24.7 Role sensitivity

| Role | Design pressure / observable outcome |
| --- | --- |
| GiftUI Maintainer | Explicit obligations at integration boundaries; replace components without hiding new platform dependencies or weakening guarantees |
| Hobbyist / Experimenter | Preset supplies ordinary resources automatically; no mandatory manual resource ledger authoring for a first screen |
| Indie Developer — Known Hardware | Override supported memory/device arrangements and receive precise compatibility failures |
| Commercial Application Developer | Reproduce resource configuration, understand ownership and identify limits and unknown costs |
| Hardware Integrator / Platform Porter | Reuse existing drivers, externally supplied storage and platform arbitration through focused contracts |
| Vendors | Provide verified presets and existing BSP/service integrations without adopting a competing resource manager |
| Community contributors | Exercise resource and lifecycle obligations using reproducible conformance fixtures |
| Product integrator | Coexist with other subsystems and preserve external resources during startup failure and teardown |
| Simulator Developer (Future sensitivity only) | Obtain sufficient facts to investigate modeled limits and resource fidelity independently of desktop consumption |

This extends existing role analysis (§11); it neither adds a supported role nor establishes new support commitments.

### 24.8 Candidate boundary probes

- Compose an owned-storage and a caller-supplied-storage variant using existing rendering contracts; verify applicable profile guarantees and ownership without changing portable views.
- Supply an unsuitable region (capacity, alignment or access restriction) and verify rejection at the responsible validation boundary before work that requires it is admitted.
- Inject failure after one acquisition succeeds; verify dependency-safe cleanup, original diagnostics and survival of externally owned resources.
- Share a simulated or actual bus/service through an external arbiter; verify that contention follows its documented policy and Host shutdown releases only its own access.
- Delay asynchronous transfer completion across stop/teardown; verify no premature reuse or destruction of outstanding storage.
- Compare declared resource facts and available linked/runtime evidence for the same reference identity; report unknowns and avoid double counting shared allocations.
- Check that effective capability claims do not exceed validated provisioning and that no mandatory allocator, runtime discovery or monitoring dependency enters the Static profile.

These are proposed evidence exercises, not claims of existing test coverage or requirements for new hardware ports.

### 24.9 Finding register and RFC routing

| ID | Finding / question | Disposition | Existing decisions |
| --- | --- | --- | --- |
| T-87 | Resource provision independent of ownership and initialization authority | Preserve owned, borrowed and externally managed access; audit actual integration gaps | H-01–03, H-07–08 |
| T-88 | Allocation strategies and memory suitability across profiles | Preserve normative guarantees; investigate supplied storage and allocator seams only where justified | H-02, H-08, H-10, H-13–14 |
| T-89 | Shared platform resources and arbitration | Delegate to existing owners; validate coexistence without exclusive platform assumptions | H-06–08, H-12–13 |
| T-90 | Acquisition, partial activation, retirement and release | Reuse lifecycle obligations; test failure and external dependency preservation | H-08–09, H-12, H-14 |
| T-91 | Phase-specific requirements and resource evidence | Preserve existing ledgers and distinguish known/unknown costs; defer new estimation infrastructure | H-09–12 |
| T-92 | Capability versus resource availability | Investigate validation/resolution ordering without merging capability resolution and allocation | H-01, H-09, H-13–14 |
| T-93 | Resource-management interoperability and comparative evidence | Selective SPEC and comparative review in §24.11; audit code and remaining platform mechanisms before selecting additional contracts | H-03, H-07–08, H-10, H-13–14 |

### 24.10 Scope, deferred work and next investigation

The Host RFC should preserve external provisioning, explicit ownership and access authority, suitable preallocated storage where required by existing guarantees, dependency-safe activation/teardown, delegated arbitration and evidence boundaries. Resolve concrete blockers against the three reference Hosts; do not mandate a new resource abstraction solely because a future use is plausible.

Future Work: a general Resource Management System; universal requirement/declaration schemas; automatic allocation, allocator selection and conflict resolution; generalized resource budgeting and estimation; runtime monitoring; hardware-aware simulation; detailed contention, power and scheduling models. This also leaves application asset infrastructure to its separate discovery (§23).

Follow-up investigation is recorded in §§24.11–24.18. Remaining work includes implementation-level allocation/ownership audit, detailed LVGL and Slint verification, and execution of the boundary probes. No implementation or API selection is authorized by this review.

### 24.11 Comparative evidence and specification anchors

**Evidence status:** follow-up discovery (2026-11-27). Selective reading of the `main` versions of SPEC-004/009/013/014/015 confirms the following constraints; this does not rebaseline the entire paper or establish implementation conformance. External documentation is comparative evidence, not a GiftUI API decision.

| Source | Established constraint / implication |
| --- | --- |
| [SPEC-004](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-004-capability-contribution-and-resolution.md) | Component contributions and Host resource policy already participate in raster resolution; fixed capacities and caller-owned resolver storage matter. Preserve one-shot borrowed-stream compatibility and allocation-free static resolution. |
| [SPEC-009](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-009-execution-cycle-and-frame-handoff.md) | Complete reservation before acceptance, one synchronous offer, no retention of borrowed stream after return and atomic logical commit. Do not use resource contention to justify producer replay or silently discard admitted facts. |
| [SPEC-013](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-013-runtime-profiles.md) | Static construction and later operations require zero heap allocation within the prescribed scope; Dynamic permits retained classes and bounded heap-backed storage. Preserve existing evidence and accounting obligations. |
| [SPEC-014](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-014-backend-integration.md) | Frame-session and display-target reservation, backend-owned derived payloads, cancellation and payload lifetimes already have focused owners. Preserve their acceptance and failure distinctions. |
| [SPEC-015](https://github.com/level-two/GiftUI/blob/main/docs/specs/spec-015-host-configuration.md) | Configuration includes component contributions and resource policy; static preset admission and teardown have no-heap requirements. Preserve current resolution and validation ordering until explicitly amended. |

| Ecosystem | Documented mechanism / lesson for Host |
| --- | --- |
| [Qt for MCUs MemoryAllocator](https://doc.qt.io/QtForMCUs/qul-platforminterface-memoryallocator.html) | Platform allocation interface for significant allocations, allocation categories, usage patterns and access coordination; smaller allocations have separate APIs. Memory suitability and ownership are not reducible to byte count or a single universal allocator. |
| [TouchGFX abstraction layer](https://support.touchgfx.com/docs/development/touchgfx-hal-development/touchgfx-architecture) | CPU, DMA2D, display controller and DMA may consume framebuffer memory; OSWrappers coordinates access. Distinguish ownership, access authority and consumer retirement. |
| [Zephyr device power management](https://docs.zephyrproject.org/latest/services/pm/device_runtime.html) | Reference-counted runtime device power management coordinates independent consumers. Delegate device authority and scoped power access to the existing platform. |
| [AppKit NSApplication](https://developer.apple.com/documentation/appkit/nsapplication) | One application object manages the main event loop and application resources. A UI session need not own the containing application or its execution infrastructure. |
| LVGL | Candidate comparison: caller-provided draw buffers, flush completion and allocator configuration. Recheck exact version/API and lifetime rules before relying on them in an RFC. |
| Slint | Open comparative research: platform integration, buffer ownership and allocator/profile constraints. No conclusion claimed here. |

The preferred hypothesis remains focused typed dependencies and ready-component injection, with preset-owned defaults. Avoid a mandatory global registry, universal allocator or competing platform resource manager. A driver may encapsulate its own resources; Host needs only facts relevant to compatibility, authority, lifecycle and evidence.

### 24.12 Allocation strategy sensitivity and lifecycle refinements

| Candidate strategy | Static sensitivity | Dynamic sensitivity |
| --- | --- | --- |
| Component-owned fixed storage | Natural candidate; prove full scoped zero-heap path | May be useful for bounded hot paths |
| Caller-provided fixed storage / linker placement | High-priority probe; prove alignment, lifetime, exclusive access where required and no hidden allocation | Useful for large buffers and special memory domains |
| Fixed arena or pool | Candidate only if compatible with existing fixed capacities, deterministic admission and lifetime rules; fixed backing alone does not prove compliance | Useful for bounded sessions or temporary data; account for overhead and exhaustion |
| System or custom heap allocator | Not permitted within the normative zero-heap scope | Candidate for allowed bounded storage; custom buffer allocation does not control all Swift ARC/class/library allocations |
| Frame scratch storage | Reuse only after all applicable consumers retire | Same; no implicit lifetime extension of borrowed operations |

Distinguish memory domain (SRAM, external RAM, VRAM), alignment, addressability, DMA suitability, coherency, residency, mutability and concurrent access. Expose only relevant facts at focused boundaries; no universal memory descriptor is selected. Runtime profile and provisioning mechanism are separate design dimensions, subject to compatibility rather than freely interchangeable.

Distinguish session lifetime, platform/device lifetime, transaction access interval and payload retirement. Candidate lifecycle is configure/validate, acquire or bind, activate, operate, quiesce, drain or cancel, release/detach; this is not a replacement for SPEC-015 sequencing. Track completed acquisitions/registrations with a profile-compatible mechanism (not necessarily heap-backed cleanup closures). For example, failure acquiring DMA after binding external SPI, obtaining storage and registering a timer must undo only the effects for which the session has authority. Preserve the primary failure and report incomplete cleanup. Never assume irreversible device effects are rolled back. Stop admission before releasing storage; completion of a logical frame or submission return is not a general retirement proof. Existing synchronous borrowed-stream rules remain mandatory; asynchronous derived-payload support beyond those rules needs separate design.

Shared access may be dedicated, partitioned, serialized, concurrent where safe, or temporarily leased. External arbitration owns priority, waiting and fairness. Distinguish temporary contention, capacity exhaustion, denied authority, unavailable facilities and permanent failure. Map these to existing focused outcomes rather than inventing new mandatory statuses. Any wait/retry must respect admission, execution-context and boundedness obligations. Never replay an accepted producer as a generic contention remedy.

### 24.13 Requirements, provision, evidence and capability integration

Separate (1) required capacity/properties, (2) supplied or reserved resources, (3) measured usage and (4) product policy. Evidence can be configuration-derived, build/link-derived, initialization-validated, runtime-observed or simulated. Preserve exact configuration/workload identity, ownership attribution and scope; report unknown costs explicitly. Account for stack, linked sections, heap, memory regions and shared allocations without double counting. Peak consumption depends on concurrent lifetimes and outstanding consumers; overlapping scratch storage is only safe if non-overlap is proven. An estimated or simulated peak is not target measurement. Existing SPEC-013/015 evidence obligations remain in force; new universal schemas and monitoring are deferred.

Separate application-facing capability, realization requirement, product policy and operational health. A DMA resource is not automatically an application-facing capability. The responsible component contributes applicable facts; Host coordinates compatibility and existing resolution. Effective capability must not exceed validated provision. Transient bus contention does not itself change the resolved capability set; use existing operational outcomes. Do not introduce dynamic capability renegotiation, hidden fallback, or additional resolution passes contrary to SPEC-004/015. Exact validation/acquisition/resolution order remains an RFC question only where the existing contract needs generalization.

### 24.14 Reference Host cross-check (seven discovery axes)

| Axis | macOS native application Host | Linux display Host on Raspberry Pi | Zephyr generic embedded Host / nRF52840 |
| --- | --- | --- | --- |
| Provision / ownership | Owned preset or externally provided view/window and application context | Owned or borrowed descriptor, mapping or presentation endpoint | Initialized Zephyr device/driver, static storage and explicit scoped access |
| Memory strategies | Static guarantee scope versus AppKit allocations; bounded Dynamic storage | Process memory, mappings and supplied buffers; bounded Dynamic path | Fixed storage, linker placement and bounded workspace; zero-heap proof |
| Shared resources | Main loop, CPU, system memory | Threads, devices, SPI where applicable | SPI, peripheral EasyDMA, timers, work queues and shared device power |
| Lifecycle / failure | Attach/detach without terminating containing app | Open/map/permission failure; separate close and unmap authority | Device readiness, partial activation and safe cancellation |
| Requirements / evidence | Attribute stack and system costs separately | Process allocations versus mappings and external costs | Linker sections, RAM/flash, stack high-water and forbidden allocation audit |
| Capability integration | Actual selected presentation endpoint | Validated format, surface and presentation capacities | Actual provisioned display pipeline and fixed capacities |
| Platform management | AppKit/RunLoop integration | Linux userspace and existing driver services | Device Tree, Kconfig, Zephyr services and C bridge outside Core |

Candidate reference evidence: macOS attach to existing window then stop UI session without stopping product; Linux inject failure after binding externally supplied display endpoint and confirm owner can still use it; nRF52840 build a supplied-storage variant with existing Zephyr driver and demonstrate normative zero-heap scope. A heap-using containing desktop application does not justify silently narrowing any Static guarantee; reconcile the exact normative scope before claiming conformance. Linux descriptor ownership does not imply mapping ownership or permission to change display configuration. Two writers to one framebuffer do not constitute safe sharing. nRF EasyDMA is peripheral-specific; do not require a general DMA channel allocator.

### 24.15 Existing product and dual-stack sensitivity

| Topology | Required separation / future evidence |
| --- | --- |
| Two displays | Independent presentation endpoints; shared bus, CPU and memory remain externally coordinated. |
| Regions of one display | External presentation coordinator owns composition, clipping, update ordering and input routing. Not equivalent to giving both stacks unrestricted framebuffer access. |
| Alternating control of one display | Explicit handoff of presentation authority after old consumers retire; establish known/unknown physical display state and routing state before activation. |

Across all seven axes: independently provision each stack; partition or safely share memory; delegate arbitration; independently stop and detach sessions; account for incremental and combined costs; resolve capabilities within each granted presentation scope; reuse platform drivers and execution services. Candidate handoff sequence: quiesce old stack, retire consumers, release authority and registrations, attach next stack, establish presentation state, activate. Failure during handoff must not imply that authority or display state has been restored. Full multi-stack composition and GiftUI Try remain Future Work (§18); the nearest Host concern is avoiding mandatory global ownership or destructive teardown.

### 24.16 Hardware Validation Lab — resource pressure coverage

| Candidate | Primary resource pressure | Evidence question |
| --- | --- | --- |
| nRF52840 + SPI TFT (reference) | Scarce SRAM, zero-heap, bounded transfer storage, shared peripherals | Can external storage and platform services preserve reference guarantees? |
| Raspberry Pi + E-Ink (future) | Slow physical update, busy state, display history | Are transfer completion, physical refresh and storage retirement distinguished? |
| ESP32-S3 + PSRAM + TFT (future) | Heterogeneous memory, DMA restrictions and buffer placement | Can component-specific suitability constraints be expressed without Core changes? |
| Existing ESP32 E-Ink reader (future) | Foreign firmware, driver reuse, dual-stack resource authority and power management | Can GiftUI bind and release only its own resources? |
| STM32 + DMA2D + LCD (optional future candidate) | CPU/accelerator/display concurrent memory access | Can the presentation boundary accommodate synchronization and retirement without exposing accelerator details to Core? |

These are proposed pressure tests, not verified device capabilities, supported ports or purchasing decisions. Exact hardware, memory access restrictions, toolchain, drivers and workload must be qualified separately. Prefer orthogonal cases over adding many similar boards. A hardware-free fixture can first exercise the authority/failure/lifetime contract; hardware then validates platform-specific assumptions. Future Simulator may model target resource facts but cannot substitute desktop measurements for target evidence.

### 24.17 Follow-up boundary probe register

All probes are proposed, not executed. Reuse existing conformance fixtures and §24.8 where possible. Record configuration identity, relevant contract, injection point, observed outcome and evidence scope. RP identifiers are local evidence labels, not requirements or implementation commitments.

| Probe | Exercise | Expected evidence | Finding |
| --- | --- | --- | --- |
| RP-01 | Externally supplied static storage | Finite capacities, lifetime and zero-heap preserved | T-88 |
| RP-02 | Insufficient capacity, unsuitable alignment or inaccessible region | Rejection before work requiring region is admitted | T-88, T-92 |
| RP-03 | Mix owned/borrowed/component-private resources | Only owned resources destroyed; external access released as agreed | T-87 |
| RP-04 | Inject failure after each relevant acquisition or registration | Dependency-safe cleanup, preserved primary failure, external resources survive | T-90 |
| RP-05 | Existing scheduler/application event loop | No mandatory second global loop; context obligations satisfied | T-89, T-93 |
| RP-06 | External bus contention | Documented admission/failure semantics; no producer replay | T-89 |
| RP-07 | Delay a permitted derived-payload consumer or model future retirement | No premature reuse/destruction; do not extend borrowed-stream lifetime | T-90 |
| RP-08 | Structurally valid backend with insufficient provision | Incompatible configuration not advertised as valid; existing resolution semantics preserved | T-92 |
| RP-09 | Profile allocation audit, including bridge and teardown | Normative Static/Dynamic evidence, explicit attribution and unknowns | T-88, T-91 |
| RP-10 | Stop one session while another consumer remains active | External stack/service continues; no unauthorized reset or destruction | T-87, T-89, T-90, T-93 |

RP-07 is bounded by current synchronous contracts; actual new asynchronous presentation semantics require a separate design. RP-10 can use a fixture consumer before a full second graphics stack is supported. Prioritize RP-01/03/04/08/09 for reference contract risk; prioritize remaining probes where they resolve a concrete integration blocker.

### 24.18 Consolidation of follow-up findings and RFC disposition

The discussion's R-01–R-20 are consolidated into the existing register rather than creating parallel T identifiers.

| Existing finding | Follow-up finding labels | Refined implication |
| --- | --- | --- |
| T-87 | R-01, R-02, R-16 | Mixed ownership; provider, owner, consumer and presentation authority are distinct. |
| T-88 | R-03, R-04 | Profile guarantees independent of suitable provisioning mechanism; prioritize external large-buffer seam over universal allocator. |
| T-89 | R-05, R-06, R-17 | External arbitration, contention semantics and independent session shutdown. |
| T-90 | R-07, R-08, R-18 | Separate platform/session lifetimes; partial activation, retirement and safe authority handoff. |
| T-91 | R-09, R-10, R-11 | Separate requirements, provision and evidence; explicit unknowns and lifetime-aware accounting. |
| T-92 | R-12, R-13 | Resource facts inform validation/resolution; operational health is not automatically effective capability. |
| T-93 | R-14, R-15, R-19, R-20 | Existing platform resource management, language bridges and orthogonal Hardware Validation Lab pressures. |

RFC preparation should preserve external provisioning, explicit authority, scoped lifecycle, partial-failure containment, delegated arbitration and existing profile/evidence obligations. Investigate public supplied-storage seams and resource-aware validation where they resolve reference blockers. Review SPEC-002 and SPEC-003 for public integration and failure boundaries, SPEC-004/009/013/014 for focused contracts, and SPEC-015 for composition; do not treat this routing as authorization to amend them. No new mandatory resource layer, allocator interface, registry, package or role is selected. Future Work remains as in §24.10, including generalized budgeting, allocation, monitoring, simulation and dual-stack orchestration. The unresolved work is a source-level audit of actual allocation paths, bridge behavior and storage signatures, full LVGL/Slint comparative verification, and execution of boundary probes. The working Host model is the coordination boundary between a compatible UI stack and the product's resources, authority, lifecycle and constraints, not the owner of the entire platform.

## 25. Frontend, Backend and Host — proposed architectural boundary

Treat the Graphics and Presentation Subsystem described in §§4–5 as the **Backend** of a GiftUI session. Give it an explicit identity so a provider can supply a complete graphics implementation and a product can select it through the composition root. A backend may use full-surface rasterization, tiles, a native display facility or a different conforming endpoint. Pixel representation, payload encoding, storage, transfer and display update policy can vary together behind its boundary.

### 25.1 Responsibilities and consumers

| Area | Responsibility | Contract used by its consumers |
| --- | --- | --- |
| Frontend | Interpret the application’s declarative UI, manage UI state and actions, and produce ordered frame work. This proposal groups semantic UI Runtime execution with the Frontend. Existing execution and interaction contracts retain their owners. | The platform execution binding supplies a serialized opportunity. The runtime determines what that step means and offers work directly to the Backend. |
| Backend | Accept or refuse frame work under the handoff contract, realize accepted output for the selected target and account for consumers of associated resources. | The Frontend relies on handoff semantics. The Host relies on requirements, lifecycle outcomes and safe retirement. Presentation-coupled input relies on the target’s evidence of an eligible displayed revision. |
| Platform input integration | Observe and normalize pointer phases, establish their presentation provenance at the target gate, and submit them to Execution. The Host selects this participant independently of the graphics Backend. | Execution consumes normalized events. The gate consumes authoritative eligibility evidence for the associated surface. |
| Host | Admit and run a compatible session within the authority granted by the product. Coordinate startup, execution opportunities, failure containment and teardown. | The product supplies a composition or preset. The Host uses participant guarantees to expose effective capabilities and report session outcomes. |

A Backend can meet these obligations through several narrow contracts. Start with the SPEC-009 `SynchronousFrameEndpoint` for the Frontend’s one-shot offer and the SPEC-014 `RasterBackendEndpoint` as the existing raster realization (§17.2). Preserve ordering, borrow lifetimes and the distinction between refusal before handoff and failure after acceptance. Specify lifecycle or target-progress access separately where a consumer needs it. Acceptance, release of a particular buffer and physical presentation establish different facts. Where physical presentation is unknown, input that requires a known displayed revision remains ineligible (§19.2).

#### Placement of platform input in the Host architecture

**Discovery recommendation.** Treat the platform input source as a replaceable Host participant alongside the graphics Backend. The term *input* also covers portable behavior with established owners. In the Frontend grouping used here, Semantic Core assigns action identity, Interaction owns hit regions, effective enabled state and gesture resolution, Execution owns event admission and seal-time validation, and the runtime coordinator validates the current model target before invoking the handler. The Host binds the source, surface and runtime session at assembly. A board preset can pair an independent touch controller with its display. A macOS window adapter can implement both roles in one object. Either arrangement preserves the same ownership boundary. SPEC-015 already distinguishes the normalized input and raster endpoint roles. A separate Swift target or product remains a packaging decision. [SPEC-011, Module Contract](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-011-interaction.md#module-contract) · [SPEC-015, Module Contract](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-015-host-configuration.md#module-contract)

**Open Host RFC question.** What is the smallest externally usable contract by which a source can associate a pointer observation with its surface, coordinate space and eligible displayed revision when presentation completes asynchronously? The Backend RFC should identify what evidence the target can supply and when it becomes unavailable. The Host RFC should specify how the binding conveys that evidence, when admission can start or resume, and how loss of eligibility reaches the source. The adapter needs no access to action records, hit maps or model generations. Section 19.2 describes the existing provenance checks and sequence cancellation rules. [SPEC-009, Presentation-coupled pointer admission](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-009-execution-cycle-and-frame-handoff.md#presentation-coupled-pointer-admission)

**Proposed boundary probe.** Display button A, then prepare a frame that puts button B at the same coordinates. Exercise refusal, accepted handoff with delayed physical presentation, and a routing change between submission and sealing. A delayed event observed on A must never activate B. After B is physically eligible, a fresh valid sequence on B should invoke its handler once. Repeat with a synthetic source at the same admission boundary while keeping the graphics Backend and UI unchanged. This tests the proposed replacement seam independently of a full Simulator. Keyboard, encoder and focus routing need their own eligibility analysis (§19.7).

### 25.2 Allocation between the proposed RFCs

The **Host RFC** derives session obligations from roles and use cases. For example, attaching an already initialized display requires explicit access rights, containment of failed startup and a safe end to access. The Host RFC owns the session’s admission decision and synchronous teardown requirement. The **Backend RFC** should explain which configurations satisfy those obligations, how an integrator assembles them, and how conformance can be demonstrated.

| Design question | Proposed owner and scope |
| --- | --- |
| What does the product choose? | The Product Composition Root selects the Frontend profile, Backend, execution and input bindings, provisioned resources and applicable policy. The Host admits that selection. |
| What does a generic graphics configuration provide? | The Backend RFC should evaluate a generic raster configuration using existing render, raster, surface and display contracts (§5). Specify the minimum target contract, defaults, full-surface and tiled options, storage requirements, supported overrides and rejection conditions. Determine which reusable assembly steps can move out of client applications by auditing actual imports, signatures and construction sites. |
| Who owns resources and capabilities? | Each owner grants access to its resource. The Backend declares its requirements and contributions. The applicable capability resolver computes the effective result, including Host policy where prescribed. The Host exposes the result and enforces session authority. SPEC-004’s current vocabulary is scoped to raster presentation. |
| Where does knowledge of the board belong? | The Host RFC defines the BSP integration boundary (§6). A board definition supplies hardware facts and provisioning. A preset selects components and defaults. A reference configuration identifies the exact verified instance. The Backend RFC defines what a display target or transport must guarantee. A board package is an optional way to distribute definitions, bindings and presets. |
| How do we change a shared contract? | Identify the consumer, the scenario it cannot support, the current specification owner and the smallest amendment needed. The two RFCs can proceed in parallel once their common boundary is explicit. |

### 25.3 Evidence for the split

1. **External integrator.** Assemble the generic raster configuration with a supplied display target using public contracts. Record which wiring the product still supplies and whether the client duplicates reusable endpoint behavior.
2. **Platform porter.** Replace Linux framebuffer presentation with an SPI/DMA backend. Build both with the same common Host coordinators. Delay transfer completion during shutdown and verify that storage remains valid through the last access. The backend must establish safe release under the synchronous teardown contract.
3. **Maintainer.** Build a recording endpoint without a framebuffer. Inspect public signatures and transitive imports for required raster storage, transport types or fabricated capability contributions. This probe exercises architectural independence. Hardware evidence is still needed for physical presentation and timing.

This section proposes an RFC boundary and review criteria. The placement of semantic UI Runtime within the Frontend, the reusable generic raster assembly and its public integration surface remain design questions. No new package layout or conformance result is established here.

### 25.4 Supplementary Backend AS-IS review and evidence baseline

**Status:** specification-level discovery, based on the preceding Backend review of `iteration-004-host` (2026-11-29). This is a supplementary branch-level baseline, not an immutable commit pin, a new implementation audit or a rebaseline of §§3 and 17. The approved contract owners and existing amendments remain authoritative. The findings distinguish documented contracts from architectural interpretations and proposed allocations.

The existing Backend is neither an unstructured collection of drivers nor an independently composable subsystem in the full sense proposed here. SPEC-014 already establishes a cohesive raster execution integration (`GiftUIBackendIntegration`, `RasterBackendEndpoint`) with strong component contracts. SPEC-009 establishes the runtime-to-endpoint boundary. What is not separately established is a Backend-wide composition authority, integration API, provisioning model and lifecycle distinct from the target Host. SPEC-015 assigns the executable target a composition root outside portable Presentation; SPEC-001 describes the reference Target Host. Thus the current coupling is primarily in target-specific application bootstrap, not portable client views or application semantics. This is a normative architecture observation; actual construction sites and dependency closure still require inspection.

| Concern | Existing contract owner / state | Implication for Host design |
| --- | --- | --- |
| Ordered operation meaning and sink | `GiftUIRenderCore`, SPEC-008/012 | Shared boundary vocabulary; do not make Host interpret operations or assign the module to a subsystem merely for packaging. |
| One-shot frame offer and disposition | `GiftUIExecution`, SPEC-009 | Runtime-to-Backend contract candidate; Host need not relay operations. |
| Rasterization and canonical encoding | `GiftUIRasterCore`, SPEC-014 | Specialized Backend-family responsibility, not a common Host feature. |
| Writable storage, descriptor, encoded pixel | `GiftUISurfaceCore`, SPEC-014 | Raster-family contracts; not universal session configuration. |
| Reservations, payload writer, transfer and health | `GiftUIDisplayCore`, SPEC-014 | Preserve authoritative target facts; Host consumes only relevant projections. |
| Frame execution integration | `GiftUIBackendIntegration`, SPEC-014 | Reuse existing endpoint; do not confuse frame execution with subsystem assembly or lifecycle. |
| Capabilities | `GiftUICapabilities`, SPEC-004 | Pure resolution remains with existing owner; current four contributors and effective result are binding. |
| Exact text package and consumer views | `GiftUITextResources`, SPEC-005 | Shared dependency: metrics and raster data must refer to the exact compatible selection through last consumer. |
| Runtime profiles | SPEC-013 | Static/Dynamic selection is not a raster strategy; retain applicable storage and evidence guarantees. |
| Session assembly, validation and retirement | SPEC-015 | Currently includes raster-specific contributions, endpoint configuration and reference workload. Candidate redistribution requires explicit review. |
| Input and actions | SPEC-002/009/011/015 | Sibling integration path; retain presentation eligibility and runtime-only semantic dispatch. |
| Failure semantics | SPEC-003/009/014/015 | Preserve correlation, acceptance, authoritative health, mandatory containment and residual policy. |

The existing 18-role Host graph contains separate raster-backend and surface/display contributions, Host resource policy, render-producer contribution and raster endpoint, rather than a single Backend subsystem role. This is evidence of flat composition at this boundary, not proof that a new graph node or a wrapper object is required. The Backend endpoint validates a selected immutable `EffectiveRasterPresentation`; it does not independently negotiate it. Full-surface and operation-major tiled paths are established alternatives inside the existing raster family (§3.6), not evidence of support for arbitrary alternative graphics architectures.

### 25.5 Responsibility and authority matrix (candidate allocation)

Separate the actor selecting a composition, the actor validating a contract, the owner executing work and the actor coordinating the session. The following is a review hypothesis; it does not supersede current SPEC-004/005/009/014/015 ownership or ordering.

| Responsibility | Product composition root / external owner | Common Host | Backend subsystem / family | Frontend or shared semantic owner |
| --- | --- | --- | --- | --- |
| Select concrete stack | Select preset or compatible providers; grant authority | Admit and coordinate selected stack | Offer realizable configuration and supported overrides | Declare producer needs and runtime profile |
| Internal graphics composition | Supply selected configuration or dependencies where needed | No mandatory knowledge of raster stages | Select and bind raster, storage, target and transport as applicable; validate their local agreement | No dependency on concrete graphics implementation |
| Cross-subsystem validation | Supply actual facts, product constraints and resource policy | Coordinate prescribed gates and reconcile guarantees | Provide truthful requirements, local validation and effective-configuration agreement | Resolver and producer retain semantic validation authority |
| Frame work | Supply application bindings | Coordinate opportunities, not frame operation dispatch | Reserve, consume once, realize output and own applicable presentation responsibility | Runtime owns derivation, offer, publication and action semantics |
| Resources | Own/provision or grant managed access; set product policy | Reconcile session obligations and lifetime across participants | Own private workspace and derived payloads; declare external needs and retirement conditions | Own profile storage and shared asset contracts as applicable |
| Capabilities | Select applicable policy and application requirements | Arrange resolution once and expose effective result | Supply applicable realization facts; no independent renegotiation | `GiftUICapabilities` owns resolution; producer supplies its contribution |
| Activation and partial failure | Retain unrelated product startup and resources | Coordinate ordering and containment | Establish readiness and clean up only acquired effects | Each owner validates and activates its own scope |
| Progress and shutdown | Provide externally granted execution and device progress | Stop session admission, coordinate synchronous retirement | Drain or safely detach lower work within permitted authority; prove no remaining access to retired backing | Runtime retires its identities and borrows; execution binding provides agreed progress |
| Presentation and input | Grant output and input routing authority | Coordinate eligibility and session routing | Provide authoritative presentation facts; report unknown when not established | Input gate and runtime preserve observed provenance and action authority |
| Health and diagnostics | Decide product-level escalation where applicable | Coordinate mandatory containment and session residual outcomes | Preserve target-local health and map frame failures | Existing failure/execution owners retain outcome semantics |
| Evidence and support | Choose and pin providers; own product verification | Check cross-subsystem assembly and reference integration | Establish family-specific conformance and supported combinations | Maintain shared semantic and profile fixtures |

No row transfers external resource ownership automatically. In particular, selecting an endpoint does not grant reset authority over a borrowed display, and logical acceptance does not prove buffer retirement or physical visibility. A subsystem-owned lifecycle is a candidate decomposition of existing obligations, not a requirement for a separate task, state machine, allocator or asynchronous teardown API.

### 25.6 Three consumer surfaces and contract dependencies

The Backend has at least three conceptually different consumers. The existing frame endpoint addresses only the first directly.

| Consumer | Information or operation needed | Not inherently needed |
| --- | --- | --- |
| Frontend / Runtime | Normalized one-shot work offer, reservation/disposition, applicable resource borrow semantics | Driver selection, pixel encoding or transport configuration |
| Host / session integrator | Admissibility and compatibility facts, activation outcomes, authority, progress, health/presentation projections and retirement obligations | Raster algorithm, region writer or internal storage types |
| Backend integrator / provider | Family-specific composition, permitted component replacement, exact resource/encoding constraints and conformance fixtures | Application action handlers, model storage or reference analyzer bootstrap |

The product composition root may also consume provider-specific configuration to construct a Backend. This does not imply that the reusable Host coordinator must expose the same configuration. The Backend RFC should distinguish a complete provider-supplied realization from an integrator assembling the existing raster family. These are different consumers, not a requirement for three packages or a universal `Backend` protocol. Audit `package` visibility, actual exported products and signatures before choosing public APIs. Preserve exact borrow and failure guarantees even if the public integration contract is narrower than today's package SPI.

```mermaid
flowchart TD
    P[Product composition root / preset] --> H[Host session coordination]
    P --> B[Selected Backend composition]
    H --> F[Frontend / Runtime obligations]
    H --> B
    F -->|One-shot normalized frame offer| B
    B --> R[Existing raster family internals]
    R --> D[Display / platform binding]
    B -->|Presentation facts| G[Input eligibility coordination]
    G --> F
    C[Shared capability and resource owners] --> H
    C --> F
    C --> B
```

This is a proposed responsibility view, not a normative call sequence or import graph. The shared owners are not a new umbrella subsystem; each retains its existing authority.

### 25.7 Backend gap register and decision routing

The B-D identifiers below belong to the supplementary Backend AS-IS review. They are discovery findings, not new Host requirements or confirmed implementation defects. Cross-reference existing H/T/AG identifiers rather than duplicate the Host backlog.

| ID | AS-IS finding | Host-side question / routing | Separate Backend discovery |
| --- | --- | --- | --- |
| B-D01 | No independently defined subsystem composition identity | H-01, T-35, AG-03: select common boundary | Define subsystem scope and provider obligations |
| B-D02 | Target executable assembles raster components | H-02, T-15, AG-04: distinguish product selection and local assembly | Audit construction sites; design reusable family assembly |
| B-D03 | Frame endpoint is not a complete subsystem integration contract | H-01, H-07–09, §17.2: identify missing session obligations | Define narrow provider-facing and integrator-facing contracts |
| B-D04 | Host graph exposes specialized raster roles | H-01–03, B4: remove unnecessary common coupling only | Encapsulate local composition without losing validation |
| B-D05 | Configuration distributed across descriptors, limits and effective results | H-02, H-09, H-11: retain cross-stack checks | Family-specific configuration, defaults and supported overrides |
| B-D06 | Host and frame lifecycles exist; subsystem-wide lifecycle not separately defined | H-08, T-90: preserve synchronous teardown and ordered containment | Local acquisition, readiness, progress, cleanup and retirement |
| B-D07 | Four-way raster capability resolution exposes internal contributors | H-09, H-15, T-34, T-92: preserve resolver authority | Study contribution projection and local compatibility; no duplicate resolver |
| B-D08 | Provisioning and cost facts distributed across owners | H-10, T-87–93: preserve scoped requirements and resource facts | Backend-local requirements, allocation and resource evidence; general resource management deferred |
| B-D09 | Component substitutability stronger than pipeline structural variability | H-04–06, T-35, AG-07: no obligatory raster stages | Compare realizations and family-local extensibility |
| B-D10 | Closed canonical RGBA8888/RGB565 BE vocabulary | H-04, H-15, T-02: avoid universalizing format | Investigate new encoding/storage semantics only when authorized |
| B-D11 | Package-level integration interfaces constrain external consumers | H-03, B3, AG-04: qualify public subsystem consumption | Select minimal family extension interfaces and independent build evidence |
| B-D12 | Validation distributed among component, endpoint and Host fixtures | H-12, AG-01–03: separate common integration evidence | Independent Backend composition/conformance suite |
| B-D13 | Driver, transport and HAL beneath display boundary | H-06–08, T-23: authority and delegated services | Define justified device/transport seams; no universal HAL |
| B-D14 | Shared text resources and capability dependencies | H-09–10, T-81–86: exact binding and cross-owner lifetime | Internal consumer access and compatibility obligations |
| B-D15 | Input is a sibling path with presentation dependency | H-07–08, T-57–60: preserve eligibility and routing | Expose authoritative presentation facts; input semantics remain separate |

For RFC preparation, H-04 and H-05 are primarily Backend-local design investigations except for their effects on Host guarantees; H-06 spans both device/transport contracts and externally granted platform access. H-03, H-08–10, H-12 and H-15 require coordinated treatment at the boundary. The original H identifiers, role requirements and evidence gates remain intact; this routing refines their ownership rather than deleting them.

### 25.8 Cross-check against existing roles and integration scenarios

| Existing role / scenario | Host must establish | Backend discovery should establish |
| --- | --- | --- |
| Maintainer / Community (R01/R08) | Common coordination remains independent of conforming graphics provider | External composition and family evolution without unrelated Core changes |
| Hobbyist / Indie (R02/R03, I1/I2) | Ready preset hides unnecessary assembly; supported overrides revalidate | Reusable defaults and focused display substitution without copying raster wiring |
| Commercial / Product integrator (R04/R10, I3–I5) | Reproducible assembly, external authority, session containment and retirement | Local requirements, known limits, health and safe handling of outstanding consumers |
| Hardware integrator / vendors (R05–R07) | Consume independently supplied subsystem and platform bindings | Support complete Backend or narrower family component providers; qualify actual foreign-driver use |
| QA (R09, I7) | Controlled opportunities, input and session observations | Family-specific golden, reservation, payload, failure and retirement evidence |
| GiftUI Try / future Simulator (I6/I8) | Ordinary caller and composition boundaries; truthful target facts | Investigate alternative producers/representations separately; no compatibility or simulator delivery commitment |

The three reference Host families already use one raster family with different realizations, profiles and presentation bindings. macOS uses full-surface RGBA8888 (Dynamic and Static); Raspberry Pi uses tiled RGB565 BE (Dynamic); nRF52840 uses bounded tiled RGB565 BE (Static). The existing 7,680-byte Pi and 2,560-byte nRF raster regions are separate from payload, in-flight and driver storage (§3.6, §3.10); do not interpret them as total Backend cost. These are reference constraints, not new connected-hardware evidence.

For dual-stack coexistence, the Host coordinates session access and input/presentation authority with the product; the Backend proves retirement of its own outstanding consumers and reports relevant output state. An external arbiter retains shared bus/device authority. For Hardware Validation Lab probes (E-Ink, heterogeneous memory, accelerators or command-only endpoint), the Host must not require artificial raster stages; the Backend investigation owns feasibility, encoding, internal synchronization, resource and update policy. Neither class expands current support scope.

### 25.9 Parallel discovery and RFC coordination

The two workstreams can progress independently on local decisions while sharing explicit boundary questions. Backend discovery is a separately scoped architecture activity, not an implied commitment to implement new graphics features. It should investigate roles and use cases, internal composability, realization models, resource provisioning, capabilities, lifecycle, public integration, reuse and independent conformance. The Host paper consumes only outcomes necessary for cross-subsystem coordination.

| Review boundary | Host workstream output | Backend workstream output | Shared review condition |
| --- | --- | --- | --- |
| Identity and assembly | Session participant obligations, selection and validation authority | Reusable configuration/assembly boundary and family-local extension model | No mandatory internal raster types in common Host unless justified; preserve all applicable checks |
| Work and presentation | Execution opportunities, input eligibility and session outcome handling | Endpoint guarantees, local reservation and authoritative presentation facts | Preserve SPEC-009/014 one-shot, no borrowed retention, no replay, pre-/post-transfer distinctions |
| Lifecycle | Session activation, failure containment and synchronous teardown | Local activation, progress, cleanup and retirement guarantees | No same-context deadlock or live access to retired backing; independent lower work only with proven independent ownership and no Host access |
| Resources/capabilities | Cross-stack policy, exact shared bindings, effective exposure and aggregate evidence | Local compatibility, requirements and resource/health facts | Existing resolver, exact text identity, ordered validation and Static guarantees remain authoritative |
| Public integration and evidence | Independent external application and common reference tests | Independent provider/adapter compilation and family conformance | Preserve bounded support, actual build evidence and distinct hardware evidence |

A proposed common-boundary amendment must identify the blocked scenario, existing owner, affected consumer and smallest change; review shared semantics once with both workstreams. Do not invent speculative common APIs merely to unblock parallel drafting. If an interface is unresolved, mark the affected design pending and use a bounded fixture or the existing reference raster path as the regression control. Existing SPEC-015 synchronous teardown remains binding unless a separate amendment is approved; an uncancellable driver is admissible only when the existing safe-retirement obligations can be met, not by assertion or timeout alone.

### 25.10 Evidence plan and scope control

Reuse AG-01–08, B1–B5, §14.1 and §25.3. Candidate focused checks: (a) inspect actual imports, visibility, `Package.swift` and construction sites to distinguish local graphics assembly from session wiring; (b) assemble a generic existing raster endpoint outside reference application bootstrap, preserving exact validation and golden output; (c) inspect a recording endpoint composition for obligatory raster parameters or fabricated contributions; (d) exercise incompatible local versus cross-stack configuration and preserve diagnostic precedence; (e) inject partial startup and delayed completion to establish correct ownership and synchronous retirement. No such probe was executed in this supplementary review.

The current Host delivery retains the three reference families, existing raster semantics and approved guarantees. New encodings, accelerators, stateful update strategies, alternate producers, general resource management, Simulator, GiftUI Try and broad dual-stack composition remain separately scoped Future Work unless explicitly authorized. No new API, package split, numerical threshold, hardware support, accepted ADR or implementation conformance follows from the AS-IS review.

**Supplementary branch references:**

- [SPEC-001](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-001-signal-analyzer-reference-application.md)
- [SPEC-002](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-002-portable-foundation.md)
- [SPEC-003](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-003-failure-outcomes-and-containment.md)
- [SPEC-004](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-004-capability-contribution-and-resolution.md)
- [SPEC-005](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-005-text-resources.md)
- [SPEC-008](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-008-rendering.md)
- [SPEC-009](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-009-execution-cycle-and-frame-handoff.md)
- [SPEC-011](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-011-interaction.md)
- [SPEC-012](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-012-canvas-path-stroke-drawing.md)
- [SPEC-013](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-013-runtime-profiles.md)
- [SPEC-014](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-014-backend-integration.md)
- [SPEC-015](https://github.com/level-two/GiftUI/blob/iteration-004-host/docs/specs/spec-015-host-configuration.md)
