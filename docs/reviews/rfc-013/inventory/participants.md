# Frontend, Backend and Input

[Inventory](README.md) · 30 December 2026 · `67a94de6` · [C03–13][contracts] · [EI-001–004, EI-006–007][proposal] · [I4-AC-001–004, 007, 009, 012][scope]

This inventory separates the **draft target** from the **current constraints**
it inherits or needs to change. Q references describe working decisions.
ADR and SPEC references identify current owners. “Open” marks a missing
choice, reconciliation or proof. No row implies a new module, allocation,
supported export or approval. All = M macOS, P Pi 1 Linux, N nRF52840-DK
Zephyr, each Static. Replacement of a bound participant means another
verified assembly. A reservation for a session, a reservation for one offer
and a loan of particular bytes end at different times.

[Composition][assembly] selects and verifies the participants. The factory
creates or binds them. Host Core activates, services and retires the session,
including cleanup after partial activation. Each owner settles its own effects.
[External access][access] uses the same verified participants. Specific instance
holders and exclusion of overlapping calls remain to be shown per assembly.
Arrows in the tables connect input dependencies to consumers. They imply
neither module imports nor transfer of ownership.

## Frontend and portable contracts

Read F04 together with [E15–18](execution.md). The UI Runtime runs the
single cycle governed by Execution. The Runtime coordinates the focused
owners using those rules. F03 prepares part of [A07](composition.md).
F10 and F13 are shared dependencies shown at the points where Frontend
uses them.

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| F01 · Frontend / logical subsystem / GiftUI | Interprets UI, determines initial and subsequent derivation, publication and what survives a failure. Host sees work and outcomes, no tree. | Assembly binds declared UI to Runtime for one session. At activation there is no publication. Frontend releases UI state and routes on retirement, even before first derivation. | F02, F04 and checked bindings → Host Core for coordination, B01 for output | Required, all. Client composes views. Public semantic extensions and replacement deferred. | [Q03][front], [FW-048][ext], [FW-049][swap]. Minimal work and outcome projection open. |
| F02 · Declarative UI / portable language and values / GiftUI with client declarations | Describes view hierarchy, modifiers, state, actions and drawing. The application controls navigation. No platform imports, service discovery or graphics queries. | Component authors supply declarations. Client supplies root or factory. Runtime evaluates transient views during derivation. Client dependencies have their own lifetime. | Portable values and client state → F03, F06, F07 | Required, all. Custom views within supported semantics. No live root attachment contract. | [ADR-008][dag], [SPEC-006][semantic], [Q04][portable]. Exact authoring changes belong to [RFC-016][author]. |
| F03 · UI requirement preparation / assembly mechanism / Frontend | Describe supported states, multiplicity, overlap and ordered alternatives. Type hints alone cannot prove value-dependent costs. No selection in views. | Component author defines behavior. Frontend prepares bounded facts before pure validation. Suppliers and client cover unknowns. Composition binds evidence. Exact intermediate retention unspecified. | F02 and owner guarantees → Application Requirements and assembly, then capability evaluation | Required function, all. Preparation technique open. No traversal of a live graph by validation. | [Q04][needs], [RFC-006][choice]. Opaque uses and unresolved geometry need coverage. |
| F04 · UI Runtime / coordinator / GiftUI | Runs the authorized step, joins focused owners, freezes reads, publishes semantics, offers directly to B02 and resolves routing once. No external pacing or device progress. | Factory binds profile and handler where applicable. Runtime manages session revisions, latest pending intent and attempt cleanup. No payload survives as retry state. | Host admission after scheduler grant, Execution, F05–15 → endpoint and session outcomes | Required, all. Existing owner sequencing, no second Host pipeline. | [SPEC-013][cycle], [first frame][first], [Q01.3][offer]. Reconcile initial delivery, first failure and transfer normalization. |
| F05 · Static realization / storage and access mechanism / GiftUI with assembly backing | Supplies bounded typed storage and phase access. Avoid duplicating semantic algorithms. Static does not select a raster strategy. | Providers reserve backing before activation. Runtime manages occupied slots, candidate and published storage, releases borrows and resets only after quiescence. | Verified limits and backing → F04 and focused owners | Required, all. Actual backing varies by target. No general public allocator implied. | [SPEC-013][profile], [Q06][static]. I4-06 proof open, including Pi port. Retired experiments supply no guarantee. |
| F06 · Semantic Core / derivation and identity / GiftUI | Traverses actual declarations with state bound before body. Owns exact structural and action-occurrence identity. No duplicate graph in Layout or Host. | Runtime provides disjoint banks. Semantic traversal derives bounded records. Atomic publication exchanges roles. Discard preserves prior complete bank. Reuse after last borrow. | F02, state-aware traversal → layout, render and interaction through borrowed views | Required, all. Internal traversal adapters only. | [ADR-035][records], [SPEC-006][semantic]. Bounded traversal, stack and forwarding costs remain I4 checks. |
| F07 · State locations and UI observation / binding mechanism / GiftUI | Preserve local state by structural identity and declaration ordinal. Distinguish client model ownership from UI attachment. No application subscriptions. | Runtime stages locations and report routes. Model holds change sink. Publication commits associations. Discard unwinds staged links. Retire on published removal, replacement or stop as applicable. | Client model or local declaration and F06 → dirty reports to Execution, reads to F04 | All, as declared. Client model varies. Observation rules remain owner-controlled. | [ADR-024][state], [SPEC-010][reports], [Q01.2][initial]. First mutations before a live binding need an owner check. |
| F08 · Scoped model access / cross-owner contract / GiftUI, client schema and profile bridge | Joins schema, owner, slot, generation and phase. A key grants no storage ownership. A generated schema supplies no domain services. | Client tooling supplies field semantics. Profile bridge validates and borrows stable backing for each read or permitted mutation. End access at scope exit, preserve backing through the last consumer. | Typed schema and current target → bodies, Canvas and dispatcher | All for model-dependent UI. Concrete bridge varies. No arbitrary model lookup. | [ADR-036][model], [SPEC-010][read]. External generation, package access and owner lifetime need verification. |
| F09 · Layout and text geometry / focused owner / GiftUI | Measures and places with checked geometry. Owns logical text decisions, glyph selection and positions. No rasterization or retained input tree. | Runtime supplies workspace. Layout borrows successful semantics and metrics, stages resolved geometry for downstream use and ends input borrows on return. Runtime resets attempt storage. | F06 and F10 → F11, F12, F14 | All, layout required, text as used. No public layout replacement established. | [SPEC-007][layout], [ADR-021][geometry]. Preserve geometry on adapter substitution. |
| F10 · Exact text package / shared asset and access contract / supplier plus GiftUI resource owner | Joins metrics and raster data under one validated identity. No ambient lookup or font choice by Backend. | Product or preset selects package and realization. Host keeps immutable binding live through the last consumer, including failure. Supplier retains any underlying loan obligations. | Compatible package → validation, F09, F12, B02 and B04 | Required by current raster path, all. Compatible package binding proposed. | [ADR-023][font], [SPEC-005][assets], [RFC-003][text]. Current package-only access conflicts with external binding. |
| F11 · Canvas and drawing plan / derivation mechanism / GiftUI with client drawing | Invokes scoped drawing after layout, at most once per occurrence per attempt. Snapshots transient paths. Backend never executes drawing code. | Frontend stages owned Canvas values. Drawing borrows read context and workspace. Immutable geometry survives reads through that offer at most. Release on every exit. | F08–09 and declared draw behavior → F12 | All when used, required for Analyzer. Custom drawing within existing vocabulary. | [ADR-037][canvas], [SPEC-012][drawing]. Use protocol Canvas over historical retained-closure wording. Migration proof pending. |
| F12 · Render lowering and combined producer / mechanism / GiftUI | Preflight before publication, then emit normalized operations in painter order inside the offer. No presentation policy. | Runtime supplies bounded workspace. Producer borrows inputs, uses sink synchronously once if admitted and reports its own failure. Release on return or discard. | F06, F09–11 and sink limits → B03 through F13 | Required, all. Drawing extends ordinary lowering without another traversal contract. | [SPEC-008][render], [SPEC-012][drawing], [Q01.3][offer]. Preserve exact producer error after transfer. |
| F13 · Ordered operation stream / shared vocabulary and borrow / GiftUI Render Core | Carries resolved rectangles, positioned glyphs and strokes with clip and damage. No semantic nodes, raw text interpretation or device protocol. | F12 emits values. Endpoint supplies sink access. Borrowed operation and resource views end in their calls. No production replay. | Producer → raster sink. Both depend on shared contracts. | Required, all. Five coverage facts remain even for simpler UI. Compatible sinks only. | [SPEC-008][render], [SPEC-014][caps], [FW-068][minimum]. Reduced minimum deferred. |
| F14 · Interaction / routing and gesture owner / GiftUI | Computes enabled state and hit order, resolves valid phases against committed routing. No driver knowledge or handler invocation. | Runtime stages Interaction's independent action keys and hit map. Commit with accepted logical frame only. Discard preserves prior routing. Captures contain identity and action generation only. Cancel or retire through Execution. | F06, F09, painter order and validated I04 → activation candidate to F15 through Execution | All for interactive UI. No external hit-test override established. | [ADR-033][action], [SPEC-011][interaction]. Current model binding and eligibility constraints apply. |
| F15 · Bound action dispatch / mechanism / Runtime plus client behavior | Rechecks identity, action generation, enabled state and current model target just before invoking the handler. Input and Backend cannot invoke it. | Assembly fixes handler and action domain. Runtime binds target generation, borrows model in mutation phase, dispatches at most once after state and completion facts. Retire routes at stop. | F07–08, F14 and admitted action → client handler → permitted model updates | All where actions exist. Client supplies behavior within the supported domain. | [ADR-033][action], [SPEC-011 dispatch][dispatch]. Generalization beyond Analyzer's structurally owned root needs review. |

**Two ownership questions remain distinct.** [Q01.2][initial] lets a
client-owned model receive admitted updates before the first traversal.
[SPEC-010][reports] describes change reports for live locations and
[SPEC-013][cycle] applies mutations before discovery. The initial mutation
destination and its valid report route need proof without a second mutation
path. Separately, a local screen with no repository still needs a valid
action target if interactive. [ADR-033][action] binds the handler to the
Analyzer root. Client independence alone cannot authorize arbitrary targets,
multiple handlers or escaping closures.

## Backend and physical output

The [Backend][boundary] is the graphics and presentation subsystem in this
view. Client presentation code describes UI. A display target accepts region
data. Physical presentation is an observation about a surface. Those terms
refer to different boundaries.

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| B01 · Backend / output subsystem / GiftUI with selected integration | Realizes output, reports acceptance, readiness, health and last access. No layout, actions, UI history or application-specific thresholds. | Factory binds compatible owners before activation. Backend owns accepted work until safe retirement. Host coordinates the session. | Validated output constraints, F13, B02–12 as applicable → F04, Host and target integration | Required, all. I4 reuses raster machinery. Separate construction outside Host unspecified. | [Q03][boundary], [SPEC-014][backend]. Independent-use limits below. |
| B02 · Frame endpoint / synchronous contract and raster implementation / Execution and Backend | Checks envelope, capacity and effective configuration. Reserves before invoking producer. No second resolver or producer replay. | Factory binds endpoint to one checked realization. Endpoint captures transfer for this offer before reset, returns outcome synchronously. Lower work can continue. | F04 calls endpoint → reservation → callback into F12 with B03 → result to Execution | Required, all. Existing endpoint reused when display changes. | [ADR-010][handoff], [SPEC-014][consume], [Q01.3][offer]. Incomplete producer after transfer conflicts with exhaustive [SPEC-009 mapping][normalize]. |
| B03 · Raster offer session / transaction mechanism / GiftUI Backend | Checks stream header before writes, consumes operations and finalizes each reservation once. An irreversible prefix excludes ordinary abort. | Endpoint opens one bounded offer session. Tracks failure and transfer, cancels before transfer where legal or finishes and contains after transfer. Ends borrows at return. | B02, F13 → B04–07 and offer facts | Required for all I4 routes. Realization-specific, reused by external display. | [SPEC-014][consume], [Q01.3][offer]. Verify first failing submission and consecutive offers. |
| B04 · Renderer and encoder / raster mechanism / GiftUI | Computes coverage and canonical opaque pixels. No font substitution, new clipping decisions or physical timing policy. | Selected raster implementation borrows operation and exact glyph data. Owns computation within bounded workspace. No retained borrowed input. | F10, F13, selected encoding and damage → B05 | Required, all. Compatible implementations preserve identical pixel meaning. | [SPEC-014 raster semantics][raster]. Independent public renderer substitution unspecified. |
| B05 · Writable surface and tile workspace / resource and contract / raster integration | Holds encoded output. Surface finish alone proves no transfer or display. | Assembly qualifies backing. Backend controls active writes. Full surface persists as configured. Tile reuse requires consumption or permitted completed copy. Release after last access. | Descriptor, stride, capacity and B04 → payload emission | Required, all. Full surface or operation-major tiles according to validated realization. | [SPEC-014 bounds][caps], [borrow rules][borrows]. Verify actual backing, aliases and peak usage. |
| B06 · Display target or adapter / integration contract / GiftUI vocabulary with supplier implementation | Reserves frame capacity, accepts regions, reports refusal, transfer and health. No second raster pipeline or implicit bus ownership. | Integrator binds device or recorder. Target owns reservation identity and local health. Finish or cancel once, retire registrations and accesses on cleanup. | B03 and B07 → B08 or recording target, outcomes to B02 and B11 | Required, all. EI-002 replaces this adapter through the same assembly. | [SPEC-014][backend], [Q03 access checks][public]. Minimal external access and conformance pending. |
| B07 · Payload writer, slot and transfer / scoped contract and bytes / Backend and display owner | Emit packed regions in order. Separate reservation, staging, irreversible acceptance and last read. A writer borrow grants no retention. | Display target lends writer access. Named lower owner retains permitted derived payload through final read or confirmed cancellation. Reuse requires last access to the slot. | B05 → B06 → B08, with progress via B11 | All, per payload. Zero damage can yield none. Copy, borrow and transfer depend on selected path. | [SPEC-014][consume], [C10][borrows]. Actual lower owner and evidence required per adapter. |
| B08 · Transport / integration dependency / platform or vendor | Carries device protocol or region writes. No authority to commit UI or change the device adapter's semantics. | Product supplies compatible implementation and rights. Transport services writes and communicates faults, completion and release. Owner retires access, retaining shared services separately. | B06, B09 if needed, B10 → completion facts to B11 | All where delivery needs transport. Can be integrated. EI-007 replaces transport under an unchanged adapter. | [Backend impact][impact], [EI-007][proposal]. Specific pair and evidence unverified. |
| B09 · Foreign driver bridge / adapter / supplier or concrete integration | Translate handles, region layout, copy or borrow and error context. No implicit ownership transfer, allocation exemption or stable binary ABI. | Integrator binds handles and callback contexts. Bridge owner accounts for staging and retains context until callbacks drain, including partial installation. | Selected adapter ↔ native driver operations. Also applicable to Input. | Conditional, all. Direct conformance can omit bridge. N requires scrutiny of firmware boundaries. | [Public API impact][api], [Q06][heap]. Exact ownership, imports and costs open per route. |
| B10 · Driver, display device and platform services / external dependency / platform or BSP | Operate device, OS surface, bus or DMA under granted rights. Do not select frame disposition or infer product lifecycle. | Product or BSP provides and arbitrates services. Initialization requires separate rights. Session returns only its grants after final access. Shared services can outlive it. | B08 and authorized resources → actual output, progress and target evidence | All physical routes. M native surface, P framebuffer/PiScreen, N Zephyr TFT. Recording substitutes output. | [Q03][boundary], [retirement][retire]. Actual progress, cancellation and visibility evidence remain target-specific. |
| B11 · Progress, health and release / operational facts / Backend and target | Separate output readiness, device health, payload reuse and known visibility. No change to immutable capabilities or prior logical commitment. | Display target owns health. Backend tracks outstanding work with platform integration from activation through last access. Independent work survives only under Q02 proof. | B06–10 → Host for session effects, target integration for I03 | Required, all. Poll, callback or synchronous completion according to binding. | [SPEC-014 health][health], [Q03][progress]. Prove progress during idle and stop without UI service dependency. |
| B12 · Presentation authority / resource right / product and target integration | Controls who may affect a surface. A bus lease, buffer release and UI commitment grant no handover. | Product grants scoped use and retains authority until old writes cannot affect the next client. This can outlast session access. | Product grants and lower completion evidence → display use and safe successor | All shared or replaceable surfaces. No general dual-stack coordinator. | [Q02][retire], [direct offer][offer]. Arbitration at irreversible writes needs target proof where authority can change. |

**Independent use has two meanings.** [ADR-007][owners] and [SPEC-014][backend]
separate lower contracts from Host and application semantics. A compatible
producer can offer work directly at B02. Host Core never relays the
operations. EI-002 changes B06 with the rest of the session intact. Neither
that test nor [discovery §25.4][discovery] establishes an independently
consumable public Backend factory, lifetime outside Host, or arbitrary
replacement of the whole graphics subsystem. The necessary consumer,
construction authority, validated inputs and retirement evidence for that
stronger reading are unspecified.

**Transport constraint.** [SPEC-014][limits] allows a full surface to
submit zero or one payload. Queued handoff or ownership transfer can retain
only permitted lower-owned data. The operation-major tiled case cannot lend
its single reusable slot to asynchronous DMA after return. It needs synchronous
consumption or an allowed bounded copy completed before reuse. Existing
[fixtures][caps] constrain P to admit a full-width 16-row RGB565 region and
N to a four-row region with no full framebuffer. These are contract inputs,
not measurements of the new integrations.

## Input and target evidence

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| I01 · Input / independent subsystem / target integration with GiftUI admission contracts | Arranges sampling or delivery, normalizes observations and preserves provenance. No hit testing, UI grants or application policy. | Assembly selects sources, binds grants and arranges registrations. Input and platform maintain progress. Retire registrations and cancel old sequences before replacement. | I02–04 → Execution, session effects to Host | All interactive reference routes. Replace source independently of display. Omission is only a candidate for workloads requiring no platform input. | [Q03][input], [SPEC-015][source]. Pointer role remains required by current contract. |
| I02 · Observation source, driver and calibration / binding / platform or supplier | Convert raw events to panel coordinates and phases. No dependence on button layout or acquisition cadence. | Product or preset supplies source and calibration. Owner configures sampling, any clock and access. Remove callbacks and release loans after last use. | Platform events or sampler → I01 and I03 | All with input. Native pointer, panel touch or scripted source. No additional event family implied. | [Application independence][independent], [Q03 review][client]. Validate calibration separately from hit testing. |
| I03 · Target-local gate / evidence boundary / concrete target | Associates each observation with an eligible displayed revision of its bound surface. Drop unknown or stale evidence and cancel affected sequence. No restamping at dequeue. | Integration binds source, surface and session. Target supplies eligibility. Gate manages source continuity and invalidates it on loss or retirement. | I02, target evidence from B11 and committed revision → I04 | All presentation-coupled input. Physical targets require physical evidence. Test-only modeled authority proposed. | [ADR-033][action], [Q03 replay][replay]. Exact evidence during partial writes, first visibility and reconnect needs proof. |
| I04 · Normalized pointer phase and source sequence / bounded values and admission / target and GiftUI Execution | Carry source, sequence, ordinal, position, phase and observation revision. Check again at submission and seal. No deferred retargeting. | Gate assigns sequence on submitted down. Execution owns admitted records, validates order and cancels invalid sequences. End on completion, cancellation or retirement. | I03 → Execution → F14 → F15 | All pointer routes. Shared provenance rules remain fixed across source replacements. | [SPEC-009][pointer], [SPEC-011][interaction]. Verify mixed batches and numeric reuse across bindings. |

The gate checks what was eligible **at observation**. Execution checks
against committed routing at two later points. An event sampled on A
cannot acquire B's revision when a queue drains. A press can span revisions
only while each phase independently passes and the same enabled identity and
action generation survive. Dispatch also checks the current model generation.
[Modeled eligibility][replay] changes the source of evidence on the test
surface only. Captured bytes, returned storage and an accepted offer alone
cannot enable an action.

**Source evidence limits.** The [module map][map] describes an earlier source
snapshot. The [Q03 independence review][client] at `b15b55e7` records Pi
calibration justified against control positions and an nRF application-specific
admission bridge. No changes under `Sources` or `firmware` between that
revision and `67a94de6` were found. These are migration checks, not proof of
incorrect calibration or verified device behavior. The [access probes][public]
describe their own compiler baseline. No new builds or hardware runs are
claimed here.

[contracts]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#session-contracts
[proposal]: ../../../proposals/proposal-007-external-application-integration.md
[scope]: ../../../iterations/iteration-004-backend-and-application-integration.md#success-criteria-and-validation
[assembly]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#q03-composition-decision
[access]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#participant-access-after-assembly
[front]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#frontend-subsystem
[ext]: ../../../future-work/fw-048-frontend-semantic-extensions.md
[swap]: ../../../future-work/fw-049-replaceable-frontend.md
[dag]: ../../../adrs/adr-008-module-dependency-graph-and-package-topology.md
[semantic]: ../../../specs/spec-006-declarative-view-semantics.md#module-contract
[portable]: ../../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#portable-ui-declarations
[author]: ../../../rfcs/rfc-016-observable-model-authoring-api.md#declaration-and-ownership
[needs]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#ui-requirements-and-conditional-use
[choice]: ../../../rfcs/rfc-006-capability-system-architecture.md#q04-adaptive-and-strict-components
[cycle]: ../../../specs/spec-013-runtime-profiles.md#run-cycle-coordination
[first]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#first-frame-after-startup
[offer]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#direct-frame-offer
[profile]: ../../../specs/spec-013-runtime-profiles.md#module-contract
[static]: ../q06/static-runtime.md
[records]: ../../../adrs/adr-035-runtime-derived-records-and-exact-identity.md
[state]: ../../../adrs/adr-024-structurally-owned-observable-reference-state.md
[reports]: ../../../specs/spec-010-observable-reference-state.md#reports-and-publication
[initial]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#initial-state-and-observation
[model]: ../../../adrs/adr-036-scoped-model-access-and-bounded-ownership.md
[read]: ../../../specs/spec-010-observable-reference-state.md#model-read-ownership-and-mutation-contract
[layout]: ../../../specs/spec-007-layout.md#module-contract
[geometry]: ../../../adrs/adr-021-canonical-text-geometry.md
[font]: ../../../adrs/adr-023-exact-font-resource-identity.md
[assets]: ../../../specs/spec-005-text-resources.md#module-contract
[text]: ../../../rfcs/rfc-003-deterministic-text-rendering-architecture.md#external-exact-resource-binding
[canvas]: ../../../adrs/adr-037-protocol-canvas-and-scoped-post-layout-drawing.md
[drawing]: ../../../specs/spec-012-canvas-path-stroke-drawing.md#protocol-and-invocation-contract
[render]: ../../../specs/spec-008-rendering.md#module-contract
[caps]: ../../../specs/spec-014-backend-integration.md#capability-requirements
[minimum]: ../../../future-work/fw-068-raster-operation-coverage.md
[action]: ../../../adrs/adr-033-bounded-application-actions-and-model-target-dispatch.md
[interaction]: ../../../specs/spec-011-interaction.md#module-contract
[dispatch]: ../../../specs/spec-011-interaction.md#dispatch-and-model-replacement
[boundary]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#common-coordination-and-raster-specific-composition
[backend]: ../../../specs/spec-014-backend-integration.md#module-contract
[handoff]: ../../../adrs/adr-010-synchronous-one-shot-frame-handoff.md
[consume]: ../../../specs/spec-014-backend-integration.md#offer-reservation-and-consumption
[normalize]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#error-handling
[raster]: ../../../specs/spec-014-backend-integration.md#raster-semantics
[borrows]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#borrowed-streams-are-not-retained-transfer-payloads
[public]: ../q03/conclusion.md#фактическая-проверка-доступа
[impact]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#backend-impact
[api]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#public-api-impact
[heap]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#static-allocation-boundary
[retire]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#drive-and-retire-a-session
[health]: ../../../specs/spec-014-backend-integration.md#operational-health-and-input-eligibility
[progress]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#opportunity-and-device-progress
[owners]: ../../../adrs/adr-007-integration-ownership-and-host-composition.md
[discovery]: ../../../discovery/giftui-host-architecture-working-paper-v17.md#254-supplementary-backend-as-is-review-and-evidence-baseline
[limits]: ../../../specs/spec-014-backend-integration.md#backend-requirements
[input]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#replaceable-input-and-application-resource-bindings
[source]: ../../../specs/spec-015-host-configuration.md#input-and-action-dispatch
[independent]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#application-independence
[client]: ../q03/client-composition.md#проверка-независимости-от-analyzer
[replay]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#deterministic-replay-across-bindings
[pointer]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#presentation-coupled-pointer-admission
[map]: ../../../architecture/module-dependencies-and-interfaces.md#boundary-map
