# Session, execution and retirement

[Inventory](README.md) · [RFC-013][r] · Q01–03 and Q06 · C05–12.
Working review at `67a94de6`, 2026-12-30. These entries describe the draft
direction with retained owner constraints. They confer no approval. Operation
names identify responsibilities, without prescribing Swift interfaces.

The product decides **when to grant UI time**. Platform integration delivers
control. Host Core decides **whether the session can use the turn**.
Execution in Frontend decides **what enters the cycle**. A frame need never
result from a valid service turn. Backend determines **what crossed the
irreversible boundary**. These decisions can share one call stack.

All = M (macOS), P (Pi 1/Linux), N (nRF52840/Zephyr), each Static.
Required means a responsibility even when inlined. Conditional means the
trigger or consumer must be present. Fixed means no independent substitution
point is established. Open items concern design, owner alignment or proof,
as indicated. See the [contract map][cards] and [review register][q].

## Session authority

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| E01 · Configured Host / integration boundary / GiftUI + assembly | Presents one compatible stack to its caller. No product lifecycle, business wiring or general participant lookup. | Factory constructs the checked inactive assembly. Participant owners retain underlying state and loans. Product keeps the assembly usable through cleanup or retirement. | Depends on [A16, A26–27](composition.md) → product, preset runner or test driver sees lifecycle and outcomes. | Required, all. Replace by fresh assembly, no live swap. | [C01–05][cards], [public boundary][api]. Export surface and inactive abandonment details open. |
| E02 · Host Core and its session / coordinator and instance / GiftUI | Coordinates startup, service and teardown. No selection, repeated validation, UI graph, device policy or external poll interfaces. | Factory supplies live bindings. Session alone owns phase, control and retirement obligations through final release. Core coordinates them. | Depends on participant bindings → reports work, failures and completion to caller. No dependency on a concrete preset. | Required, all. One lifecycle authority, fixed. | [Composition][composition], [access][access]. Actual isolation of mutable bindings pending I4-06. |
| E03 · Public lifecycle entry / admission rule / GiftUI | Checks authority, binding, phase and non-reentry before owner access. Safe rejection leaves work and health intact. Cannot downgrade an internal invariant. | Bound to E02 by assembly. Caller presents live access for one operation. Stale calls cannot affect a successor. Physical guard ownership unspecified. | Authorized product or runner → entry → Core or explicit rejection to caller. Active stop signaling has separate authority. | Required, all. Fixed semantics, structural exclusion possible. | [Public entry][entry], [companion][layers]. Safe rejection before overlapping access needs proof. |
| E04 · Startup / coordination step / Host Core | Explicit synchronous activation once. No UI derivation, offer, acquisition of application data or activation by registration. | Product or runner calls after infrastructure preparation. Host activates and leaves initial demand with no publication, or returns original failure after E05. Product holds stop intent during the call. | Requires valid assembly, authorized context and notification path → caller learns outcome before first UI grant. | Required, all. Same path through runner. | [Startup][start], [stop intent][early], [first frame][first]. Reconcile first model access with [current activation][activation]. |
| E05 · Provisional effects and failed-start cleanup / ownership obligations / Host + suppliers | Account for partial effects, including a failing registration. No cleanup by a later service call or success-only accounting. | Start owner records obligations before foreign calls. On success they remain covered by session lifetime. On failure revoke and drain in safe order before return. Prior external probes remain with their owners. | Requires supplier guarantees and access evidence → caller regains usable loans, original cause and no live failed instance. | Required for acquired effects, all. Different suppliers may guarantee no surviving effects or expose partial ones. | [Cleanup][cleanup]. Cleanup-only access after internal failure is proposed. Prove actual detach paths and progress. |
| E06 · Service turn / coordination step / Host Core | Rechecks control before ordinary eligibility. Retires if required, otherwise admits at most one Runtime opportunity on a scheduled UI turn. No recursive service or device polling obligation. | Caller supplies serialized turn. Core keeps session state across turns, reports pending work and finalizes owed effects before safe exit. | E03, E08, E23 and participant readiness → E16 if eligible → outcome, remaining UI work, presentation and shutdown state to caller. | Required, all. Fixed semantics across drivers. | [Service][notify], [progress checks][checks]. Exact observable work and outcome fields open. |

Validation rejection creates no session. A mismatched constructed instance
is retired by the factory before exposure. These differ from E05 and from
an ordinary first-frame failure after E04. The [factory contract][factory], [construction loans][reserves] and
[stop-intent decision][early] leave a review case. When the
caller declines to start a successfully returned inactive assembly, who
discharges each construction-time loan or registration, and what can still
be pending? The absence of activation alone cannot prove absence of access.

## Platform and scheduling

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| E07 · Event loop and authorized execution context / external environment / platform or product | Delivers serialized control and handles waits. No authority to bypass admission. No dedicated thread required. | Product or platform supplies context before use, keeps it available through shutdown, then may continue serving other clients. | Environment delivers callbacks and scheduled calls → scheduler, integrated devices and Host. | Execution context required, all. Native loop, manual firmware or deterministic driver. | [Startup][start], [shutdown delivery][delivery]. Affinity and any executor handover need evidence. |
| E08 · Scheduler / policy role / product or runner | Chooses first and subsequent UI grants, enforces any chosen FPS cap and honors mandatory pacing. No frame cap on shutdown or device service. | Product selects policy. Scheduler maintains waits and timing state as needed through last service. No common Host deadline from first fact. | Uses E07, E09, E11 when timed, E12 and E14 → calls E06 at eligible times. | Required role, all. Supplied by product or preset. | [UI timing][timing], [current pacing][pacing]. Analyzer-specific timestamps and service bounds stay at integration pending migration. |
| E09 · Platform Execution Binding / infrastructure contract / assembly + platform | Connects wake delivery, safe waiting and serialized service. No input dependency, automatic UI grant or delivery acknowledgement. | Integrator or preset installs for the live session before signals. Preserve early and racing notifications until wait reconsideration. Detach and drain before backing release. | Uses platform primitives → runtime requester and Host notification reach scheduler. Integration supplies service independently of UI availability. | Required, all. Replace independently even with no Input or clock. | [Progress][progress], [platform review][platform], [ADR-038][graph]. Check races, identity, lifetime and wake delivery. |
| E10 · Runner and optional Service Plan / convenience and derived information / preset or product integration | Can call startup, combine due work and drive E06. No new lifecycle, mandatory plan from Core or universal device protocol. | Selected by integration. Runner maintains any combined wait information for participating tasks, refreshes after signals and releases registrations when done. | Uses E07–09 and participant conditions → hides loop details from app author. | Optional, all. Manual scheduling or autonomous progress can omit the plan. | [Progress][progress], [public operations][api]. Plan representation unspecified. |
| E11 · Clock or timer / consumer dependency / platform, participant or test | Supplies time properties required by a specific consumer. Neither Core clock nor common time base. | Consumer selects internal source or integration supplies one. Provider keeps it usable for dependent work. Consumer handles missed deadlines or clock loss. Shared source can outlive UI. | Source → scheduler, timed Input, Backend or test. Compare times only with compatible units, origin and precision. | Conditional, all. Event-only participants can omit. Controlled time for replay. | [Clock dependencies][time], [paused services proposal][services]. Verify actual consumers, including sleep behavior. |
| E12 · Inter-frame progress / operations / subsystem + platform integration | Poll, receive events or advance autonomous devices while UI is idle or blocked. A check or completion alone grants no frame. | Assembly arranges any [extra access A28](composition.md). Input and Backend manage device state with platform. Keep necessary completion evidence until final access even with UI admission closed. | Device → adapter → relevant observation, readiness, health or release to session. Required check times → scheduler. Core need not know external interfaces. | Required where progress is owed, all. Poll, callback or autonomous service by integration. | [External access][access], [progress checks][checks]. Prove exclusive access during an offer and bounded progress on each route. |

[Platform review][platform] distinguishes a sleeping owner from a manual
loop. For M check the window's authorized executor. For P check an event
between testing for work and sleeping. For N check device preparation on
the BSP loop and touch sampling between UI grants. These are review probes,
not implementation choices or evidence of DMA on a reference target.

## Work, execution and transfer

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| E13 · Runtime wake / mechanism and state / Frontend Execution | Coalesce wake reasons for admitted work, semantic dirtiness and pending presentation. Preserve individual admitted facts. No acknowledgement by scheduler notification or device service. | Assembly binds one requester. Runtime owns one reason set and outstanding bit. Idle entry takes them before admission. New demand survives through later entry or quiescence. | E15 and E18 → requester on empty-to-nonempty transition → platform scheduling via E09. | Required, all. Requester binding varies, canonical state fixed. | [Wake][wake], [ADR-038][graph]. Relationship to E14 under backpressure needs proof. |
| E14 · Host work notification / signal / GiftUI + platform | Distinguishes UI demand from urgent shutdown. Initial invalidation, later demand and actionable output feed UI. Shutdown interrupts a pending UI wait. No synchronous reentry or confirmation of work. | Core retains shutdown state. Integration preserves reasons across coalescing and sleep until reconsidered. Session binding ends after necessary delivery and safe detach. | Host → E09 → E08, which arranges E06. A shared physical wake is possible. | Required, all. One semantic notification path, transport varies. | [Notification][notify], [shutdown][delivery]. No new Runtime reason for shutdown. Exact delivery binding open. |
| E15 · Invalidation and fact admission / mechanisms / Frontend Execution + producers | Separate dirty intent from bounded, ordered state updates, completion facts and input. Explicitly refuse excess. Domain activity alone has no UI effect. | [Client adapter X08](clients.md), Input and approved completion producers submit. Runtime owns admitted portions until seal, application or prescribed cancellation. Initial demand starts at activation. | Producers → Runtime admission → E13, E16. Only eligible owner-defined completions affect semantics. | Required machinery, all. Sources conditional and selected by assembly or client. | [Initial state][initial], [seal][seal]. Receiver for immediate facts before first live observation remains open. |
| E16 · Runtime Execution / cycle coordinator / Frontend | Seals one batch, coordinates mutation, freeze, derivation and publication, invokes E17 when due and finalizes once. Neither product scheduling nor session phase owner. | Selected Runtime supplies coordinator and bounded work state. One serialized opportunity owns cycle identity, temporary access and staged effects until finalization. Published state belongs to semantic owners. | E06 → Runtime → focused UI owners and endpoint → outcome to Core. Pointer prefix staged at seal, then state facts, completion facts and validated actions. | Required, all. No public alternate cycle or Frontend selected. | [Frontend][front], [ADR-011][publication], [cycle][cycle]. Map ordered effects on interrupted work. |
| E17 · Direct offer and handoff / transaction and result / Execution + Backend | Execution offers once. Endpoint may decline before production, or invoke the producer with its sink. Stream flows to Backend. Host neither relays operations nor commits twice. | Execution reserves candidate and revision. Backend reports irreversible transfer in this synchronous result. Execution correlates same-call producer outcome, commits accepted frame and routing once or aborts unaccepted work. Borrow ends within call. | Runtime → endpoint → producer → sink. Disposition and transfer evidence → Runtime. Later health, visibility and payload release are separate. | Required for an offer, all. Endpoint selected at assembly, one-shot semantics fixed. | [Handoff][offer], [ADR-010][handoff]. [Normalization][normal] conflicts with [post-transfer case][raster]. Encoding and supplier evidence open. |
| E18 · Pending presentation intent / bounded value / Runtime Execution | Retain latest semantic revision and retryable refusal count. No operation replay or retained producer. Backpressure consumes no refusal budget. | Runtime creates on eligible pressure or refusal, supersedes on newer revision, clears on acceptance or prescribed failure. Terminal exhaustion makes affected presentation unavailable. | E17 result → E13 and Core work summary. Backend readiness and scheduler pacing enable another opportunity. | Conditional, all. Fixed responsibility. Finite bounds belong to approved owner contracts. | [ADR-012][retry], [recovery][recovery], [first frame][first]. Preserve pacing and distinguish readiness from acceptance. |

**Two ownership ambiguities for contract review.** [Session progress][progress]
attributes preservation of pending output to Core. [SPEC-009][wake] locates
the retained revision and count in Runtime. The inventory reads preservation
as Core coordinating service of Runtime-owned work. No second stored intent
is established. Likewise the Host execution responsibility in [C07][cards]
controls admission to E16, while [Execution inside Frontend][modules] owns
sealing, the call to Backend and transaction finalization.

**Check still needed.** After backpressure, a presentation wake can already
be outstanding when a state fact arrives. [SPEC-009][wake] supplies no
second empty-to-nonempty transition for that fact. If an event-driven loop
is waiting only for output readiness, what causes reconsideration of the new
UI demand within any applicable service bound? Verify C06/C07/C10 with the
display still busy and no incidental poll. Distinguish the obligation to
preserve work from the need to schedule it, without assuming a second wake
owner or a universal timer.

## Failure, product response and shutdown

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| E19 · Owner outcomes and operational health / facts and mutable state / detecting participant + GiftUI contracts | Detect, contain and preserve exact local cause, scope and effects. Health is independent of capabilities and diagnostics. No client error transport in the target. | Detecting owner produces bounded outcome for the call and maintains required evidence and authoritative health through dependent use. Integration owns correlation where needed. | Owner → execution correlation and Core. Later device failure → health path, never late refusal. | Required for fallible operations, all. Concrete mappings vary by owner. | [ADR-014][failure], [health][health], [client boundary][client]. Review configured rejection transport in [SPEC-013][mutation]. |
| E20 · Failure disposition / coordination and outcome / Execution + Core | Apply all mandatory effects, determine remaining safe work. First detected failure per offer retains origin and phase. A later fault may require shutdown without replacing that cause. | Execution finalizes actual progress. Core preserves session consequences and any shutdown cause through retirement. Exact producer error stays with its owner. | E19 + E17 → E06, E21 and E23. No policy consultation to finalize. | Required, all. Fixed ordering. No generic retry or collection. | [Cases][cases], [RFC-005][outcomes]. Map all F-01–06 incl. combined faults and no-call cases. |
| E21 · Product response / external decision / client product | Caller acts after safe return. Can stop, continue permitted work or construct anew after retirement. Cannot relax containment or replay actions. | Product owns decisions and local errors beyond UI lifetime. No reusable Host policy table or client error handler in draft. | E20 and lifecycle results → caller → optional stop or fresh assembly. | Product-specific, all. No mandatory callback. | [Product response][response]. Reconcile [ADR-015][policy] and [current routing][routing] before migration. |
| E22 · Diagnostics / optional projection and sink / GiftUI + integration | Observe established outcomes, warnings and health. No admission, policy, control flow, client-error reporting or replacement of required setup outcomes. | Participant or integration projects selected bounded records. Sink owner manages storage until drop, consumption or detach. Concrete installer and retention unspecified for new Host. | Authoritative owner facts → optional projection → product or tools. No feedback into correctness. | Optional, all. Configurable or absent. | [ADR-016][diagnostics], [health][health]. Verify disabled, saturated and failing sinks. |
| E23 · Stop intent and shutdown requirement / control signal and state / product + Core | Active authorized stop or loss of operability closes ordinary admission. Preserve cause and service control even during a callback. Neither request nor notification certifies completion. | Product holds intent during E04. Once active Core owns shutdown through E24. Concurrent requests converge. Loss of delivery leaves shutdown and loans pending. | Product or detecting participant → Core → E14 → E06 at first safe boundary. No terminal-fault dependency on client stop. | Required, all. Signal transport specific to binding. | [Public entry][entry], [delivery][delivery]. Prove safe stop during active access and both wake orders. |
| E24 · Teardown and quiescence / coordination and release proof / Core + participants | Synchronous, ordered, idempotent retirement. Close delivery, finish owed work, revoke access, detach and drain. No timeout-based free, reset of borrowed services or same-instance restart. | Core directs owners. Keep backing, executor, loans and completion paths until last direct and indirect access. Release session owners, reset eligible storage, invalidate runtime use. Separate surface handover from memory return. | E06 → participants → last-access evidence → caller learns completed stop. Independent platform work may survive only with independent backing and no path to retired session or loans. | Required, all. Actual completion mechanisms differ. No two-phase Host retirement selected. | [Retirement][retire], [stream lifetime][borrow]. Qualify uncancellable operations and callback retirement. Same blocked executor cannot deliver a required completion. |

**Owner alignment, before any migration.** Current [SPEC-015][activation]
couples activation with first candidate and Analyzer registrations. Its
[teardown][today] includes stopping source delivery. The draft distinguishes
closing access to UI from stopping an independent client source. Current
[SPEC-003][residual] and [SPEC-015][routing] still govern residual policy.
Review the nine contexts and explicit exceptions under I4-08. A successful
return from startup, a committed logical frame, observed eligibility and
permission to reuse memory each need their own evidence.

The [offer result][offer] has to distinguish a complete zero-damage acceptance,
a false acceptance for incomplete production and a true transfer followed
by incomplete production. The last case preserves acceptance and requires
runtime safety containment even when a transport error was detected first.
The [two-byte ceiling][size] and [opaque endpoint boundary][opaque] remain
current constraints. The draft selects neither encoding nor a separate
receipt. [FW-010][repair], [FW-013][containment], [FW-065][secondary],
[FW-066][async] and [FW-067][cancel] keep stack repair, extended recovery,
additional error reporting, asynchronous startup and cooperative cancellation
outside this inventory's target mechanisms.

[r]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md
[cards]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#session-contracts
[q]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#open-questions
[api]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#public-api-impact
[composition]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#q03-composition-decision
[access]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#participant-access-after-assembly
[entry]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#public-lifecycle-entry
[start]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#startup-authority-and-service
[early]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#stop-intent-during-startup
[first]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#first-frame-after-startup
[cleanup]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#failed-start-cleanup-ownership-and-failure-delivery
[notify]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#scheduler-notification
[checks]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#inter-frame-progress-checks
[factory]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#public-assembly-operation
[delivery]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#shutdown-delivery
[timing]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#ui-scheduling-authority
[progress]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#opportunity-and-device-progress
[time]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#clock-dependencies
[initial]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#initial-state-and-observation
[front]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#frontend-subsystem
[offer]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#direct-frame-offer
[modules]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#module-responsibilities
[client]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#client-errors-at-integration-boundaries
[cases]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#failure-case-disposition-for-public-review
[response]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#product-response-after-return
[retire]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#drive-and-retire-a-session
[borrow]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#borrowed-streams-are-not-retained-transfer-payloads
[platform]: ../q03/platform-execution.md
[layers]: ../../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#public-assembly-and-integration-boundary
[activation]: ../../../specs/spec-015-host-configuration.md#activation
[pacing]: ../../../specs/spec-015-host-configuration.md#opportunity-and-pacing
[graph]: ../../../adrs/adr-038-construction-graph-and-operational-contracts.md#decision
[services]: ../../../rfcs/rfc-007-delegated-services-architecture.md#summary
[wake]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#wake-requests-and-pending-presentation
[seal]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#opportunity-and-sealing
[publication]: ../../../adrs/adr-011-serialized-run-cycle-and-publication.md#decision
[cycle]: ../../../specs/spec-013-runtime-profiles.md#run-cycle-coordination
[handoff]: ../../../adrs/adr-010-synchronous-one-shot-frame-handoff.md#decision
[normal]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#error-handling
[raster]: ../../../specs/spec-014-backend-integration.md#offer-reservation-and-consumption
[retry]: ../../../adrs/adr-012-bounded-handoff-refusal-recovery.md#decision
[recovery]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#refusal-recovery
[failure]: ../../../adrs/adr-014-bounded-cross-layer-outcomes.md#decision
[health]: ../../../specs/spec-003-failure-outcomes-and-containment.md#operational-health-and-diagnostics
[mutation]: ../../../specs/spec-013-runtime-profiles.md#shared-pipeline-failure-and-mutation-seam
[outcomes]: ../../../rfcs/rfc-005-failure-diagnostics-propagation.md#bounded-public-execution-and-failure-outcomes
[policy]: ../../../adrs/adr-015-layered-failure-disposition.md#decision
[routing]: ../../../specs/spec-015-host-configuration.md#error-handling
[diagnostics]: ../../../adrs/adr-016-non-authoritative-diagnostics.md#decision
[today]: ../../../specs/spec-015-host-configuration.md#operational-state-and-teardown
[residual]: ../../../specs/spec-003-failure-outcomes-and-containment.md#residual-policy-seam
[size]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#performance-requirements
[opaque]: ../../../specs/spec-013-runtime-profiles.md#backend-requirements
[repair]: ../../../future-work/fw-010-backend-transport-submission-retry.md
[containment]: ../../../future-work/fw-013-fine-grained-failure-containment-recovery.md
[secondary]: ../../../future-work/fw-065-secondary-frame-failures.md
[async]: ../../../future-work/fw-066-asynchronous-host-startup.md
[cancel]: ../../../future-work/fw-067-cooperative-startup-cancellation.md
[reserves]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#mandatory-reservations-before-activation
