---
id: RFC-005
feature: giftui-mvp-architecture
title: Failure and Diagnostics Propagation Architecture
status: draft
authors:
  - Yauheni Lychkouski
created: 2026-08-15
updated: 2026-12-29
proposal:
  - PROPOSAL-007
  - PROPOSAL-003
related_rfcs:
  - RFC-013
  - RFC-002
  - RFC-003
  - RFC-004
  - RFC-006
  - RFC-007
related_adrs:
  - ADR-010
  - ADR-012
  - ADR-014
  - ADR-015
  - ADR-016
  - ADR-017
related_specs:
  - SPEC-003
  - SPEC-004
  - SPEC-005
  - SPEC-009
  - SPEC-013
  - SPEC-014
  - SPEC-015
related_future_work:
  - FW-009
  - FW-010
  - FW-012
  - FW-013
  - FW-065
related_explorations: []
related_spikes: []
supersedes: []
superseded_by: []
target_milestone: MVP
---

# RFC-005: Failure and Diagnostics Propagation Architecture

## Static integration

**Post-MVP draft amendment · 27 December 2026.** The maintainer narrowed
the [Host matrix](rfc-013-external-application-and-backend-integration.md#static-runtime-scope)
to one Static runtime to simplify integration. The earlier MVP profile comparisons at `7fdf9549` in this file
retain their original scope. The new Host uses cross-target checks on macOS, Pi 1 ARMv6 and nRF52840.

Compare the same typed failures, containment decisions and cleanup on the three targets. Retain the diagnostics-disabled check and review SPEC-003. See the
[transition record](../reviews/rfc-013/q06/static-runtime.md) for owner
review before any change to approved contracts.

## Client failure ownership — 2026-12-23

The maintainer clarified [RFC-013 Q03](rfc-013-external-application-and-backend-integration.md#client-composition-and-declarative-ui)
after review of a repository with exclusive subscriber slots. The earlier
F-04/F-05 discussion preserved partial mutation and exact rejections but
left the term *host* ambiguous. Client setup, subscription failure, domain
recovery and partial subscription cleanup belong to client code. A client
may surface an error through UI state. GiftUI owns the outcome of admitting
and applying that update. If delivery also fails, each cause stays with
its owner.
UI shutdown must not stop a client's repository or retry its business action.

Test a failing second subscription while the UI remains usable, an admitted
partial mutation and a terminal UI fault while measurement continues.
Reconcile SPEC-001/003/009/013/015 before changing owner policy. Existing
mandatory effects and no-policy cases remain authoritative.

### Client code at the integration boundary

**29 December 2026 · Q01/Q03.** The [F-04/F-05 decision](rfc-013-external-application-and-backend-integration.md#client-errors-at-integration-boundaries)
also covers client errors inside integration callbacks. The proposed
GiftUI failure path carries no client cause, even opaquely. The client
may handle a failed action and finish a valid update. GiftUI can then
publish that state normally. A separate refusal of UI admission or an
incomplete GiftUI operation follows its own contract.

For migration, vary the client cause while keeping the GiftUI operation
and effects identical. Require identical GiftUI outcomes. Then vary the
applied effects and check finalization, prior dirty intent, publication
and permitted work with diagnostics disabled. Preserve the current exact
rejection and context until the SPEC-013/015 changes are approved.

## RFC-013 companion amendment — 2026-11-28

**Draft amendment, reopened by explicit maintainer instruction:** “you can
proceed with updating other related RFCs - putting them into draft state.”
The maintainer separately directed that related ADRs remain unchanged until
RFC acceptance. The prior approved revision
is recoverable with `git show 87490c93f792170891a21fad8446c8e93639bb33:docs/rfcs/rfc-005-failure-diagnostics-propagation.md`.
The new draft does not revoke accepted ADRs or change approved Specs. Those
remain the implementation authority. This amendment is post-MVP under accepted
PROPOSAL-007, not an expansion of the historical MVP milestone below.

### Bounded public execution and failure outcomes

Recommend bounded public outcomes that preserve the caller's valid next actions
without requiring application code to reproduce internal framework catalogues.
One non-reentrant wake binding requests a later serialized opportunity. Existing
owners retain admission, exact rejection/context, containment, publication and
handoff authority. Mandatory effects precede product decisions and optional
diagnostics. Correctness-relevant rejection/context cannot become diagnostic-only.

The [F-01–06 case table](rfc-013-external-application-and-backend-integration.md#failure-case-disposition-for-public-review)
is the proposed Host projection review input, not a replacement error catalogue.
Review activation versus active cycle, actual mutation, semantic publication,
accepted handoff and permitted recovery separately. Current SPEC-015 treats
first-root failure as failed activation with cleanup and a fresh Host.

**Q02 · 29 December 2026.** In the [synchronous startup decision](rfc-013-external-application-and-backend-integration.md#startup-authority-and-service),
`start()` returns the original activation failure after
[retiring partial effects](rfc-013-external-application-and-backend-integration.md#failed-start-cleanup-ownership-and-failure-delivery),
including registrations made by a failing call. Cleanup does not depend on
a later `service()`. Once active, first-frame failures follow Q01.1.
Under [Q02 option A](rfc-013-external-application-and-backend-integration.md#stop-intent-during-startup)
product stop intent during activation creates no cancellation outcome.
A failing registration retains its original cause even if its callback
also recorded stop intent for the product.

**Q02 public entry · 29 December 2026.** The
[RFC-013 admission boundary](rfc-013-external-application-and-backend-integration.md#public-lifecycle-entry)
returns an explicit rejection when it can prevent an invalid public call
before any nested operation starts. A diagnostic warning is optional
under ADR-016. The rejection leaves the outer operation and session health
unchanged. A valid stop signal during active service still takes effect.
Preserve the exact SPEC-009 or SPEC-015 failure, scope and mandatory effects
if an internal invariant has been violated. This distinction requires
owner review under ADR-014/015 and SPEC-003/009/013/015.

**Q02 delivery · 29 December 2026.** If the platform cannot deliver
[shutdown service](rfc-013-external-application-and-backend-integration.md#shutdown-delivery),
ordinary admission stays closed. Host retains shutdown and the original
cause. A failed post or elapsed time cannot authorize release, substitute
for last access or move teardown into a callback. The common notification
requires no delivery result. Completion depends on a safe service turn.

**Q01 and Q03 · 29 December 2026.** The [consumer of time](rfc-013-external-application-and-backend-integration.md#clock-dependencies)
assesses a clock fault or missed deadline against its own contract. Apply
ordinary containment and reporting to the resulting failure. Host closes
ordinary admission on loss of session operability. A timeout alone cannot
establish last access to borrowed storage.

**Q01 · 28 December 2026.** Under [external UI scheduling](rfc-013-external-application-and-backend-integration.md#ui-scheduling-authority),
missing a product frame target alone creates no Host failure. Application
buffer overflow belongs to the client before admission. Preserve explicit
GiftUI admission refusals, required device timing failures, mandatory paced
recovery and operational health checks. Current SPEC-001/015 conformance
still requires the target integration to meet its service bounds.

**Q01.1 maintainer direction · 27 December 2026.** The preceding draft
at `26bf6c34` left the response before the first publication open.
[The ordinary frame rule](rfc-013-external-application-and-backend-integration.md#frame-failures-and-containment)
now applies after activation. Subsystems perform mandatory containment.
Host continues permitted work on a noncritical failure and initiates
retirement on loss of session operability. Host closes ordinary admission
and retains the cause before [signaling `.shutdown`](rfc-013-external-application-and-backend-integration.md#scheduler-notification),
even behind pending UI work. The scheduler needs only the work reason.
The service outcome preserves the failure and confirms completed retirement
only after last access. Preserve mandatory containment,
including SPEC-010 restrictions when no prior root exists. SPEC-015
routing still needs owner review. Frame order adds no policy call.

Applied mutation is not rolled back. After backend acceptance, never convert a
fault to late refusal or replay application effects/one-shot production.

**Q01.3 maintainer direction · 28 December 2026.** The
[direct offer decision](rfc-013-external-application-and-backend-integration.md#direct-frame-offer)
settles how Execution distinguishes two incomplete producer outcomes
previously indistinguishable from disposition alone. The Backend reports
irreversible transfer in the same synchronous offer result. Without transfer,
an incomplete body paired with acceptance is a contract violation. After
transfer, preserve acceptance, commit once and retain the exact producer
error with runtime-scoped `.safetyNotProven` and quiescence. A completed
zero-damage frame can be accepted without a payload. Transfer evidence
is independent of the reported cause and diagnostic delivery. Review
SPEC-009/013/014 normalization and SPEC-015 routing before adoption.

Q01.3 defers stack-specific repair. The references to integration-local
recovery below describe where such a policy would belong. They impose no
new requirement to repair the display or resume a failed transport.

**Q01.4 maintainer revision · 28 December 2026.** The
[frame offer boundary](rfc-013-external-application-and-backend-integration.md#failure-case-disposition-for-public-review)
preserves the first detected failure through finalization with its
original cause, origin and phase. A later failure may change the safe
disposition without replacing that cause. The earlier collection for
debugging added storage and configuration without a demonstrated caller
need. This revision removes the collection, its default and capacity checks.

Preserve each owner's required evidence, including the exact producer
error after transfer under SPEC-014. Apply all mandatory constraints
independently of product input. The public result communicates the
actual handoff and remaining safe actions even if diagnostic delivery fails.
Additional failures may be projected diagnostically. This change is scoped
to one frame offer. The separate client and UI failures described in
[client failure ownership](#client-failure-ownership--2026-12-23) retain
their respective owners.

#### Product decisions outside Host

**Q01 · 29 December 2026.** [Option C for F-03/F-06](rfc-013-external-application-and-backend-integration.md#product-response-after-return)
keeps the detecting owner and coordinator responsible for all mandatory
effects. The reusable Host needs no residual policy dependency. The product
acts on a safely returned outcome. It cannot authorize continuation of an
inoperable session. Required local protection still applies when returning
would itself be unsafe.

For a transport fault followed by incomplete production after transfer,
keep the first cause, the accepted handoff and the exact producer failure
at its owner. Apply runtime quiescence and initiate retirement, with no
product callback during finalization. The current SPEC-003/015 tables and
no-call rules remain binding pending review under ADR-015. Check bounded
retry, terminal refusal and post-transfer health before migrating any route.

F-01/02 require owner-specific classification and normalization. F-03 keeps
mandatory mechanics separate from product choice. [F-04/F-05](#client-code-at-the-integration-boundary)
keep client errors local and preserve GiftUI admission and mutation semantics.
F-06 preserves pacing, terminal unavailability and post-handoff health.
Owner review of the mapping and migration remains open. Public names and
finite representation remain Spec work.

Alternatives: generic failed/retry loses publication/handoff information; exporting
all internal cases couples consumers to implementation; focused bounded outcomes
retain necessary distinctions. Validate pre-mutation rejection, partial mutation,
initial root failure, retained previous root, preacceptance refusal and accepted
transfer fault across targets. Normalizer consolidation needs differential
implementation evidence, not merely matching names. ADR-014/015/016 and exact
SPEC-001/003/009/013/015 mappings stay authoritative pending later amendments.

[Maintainer answers and amendment routing](../reviews/rfc-013/answers-and-companion-amendments.md)
record the current review scope. The retained sections below describe the
prior design; where this amendment proposes a difference, it remains a candidate
until RFC review, ADR acceptance and the affected Spec gates.

## Summary

This RFC is the independently reviewable cross-layer failure decision cluster
under PROPOSAL-003. It proposes that fallible GiftUI boundaries return
structured outcomes, that detecting layers perform only contract-mandated
containment, that coordinators apply required transaction rules, and that
target composition chooses only the remaining safe product dispositions.
Diagnostics remain best-effort observations with no control-flow authority.

```text
layer detects a condition
    -> contract-mandated local containment
    -> explicit bounded outcome propagates toward its coordinator
    -> coordinator applies required publication/handoff disposition
    -> composition policy selects among any remaining safe product choices

post-handoff presentation condition
    -> bounded backend-local health, recovery, and input gating
    -> no change to committed logical frame

optional diagnostic record
    -> optional bounded projection and filtering
    -> sink, counter, buffer, stream, or omission
    -> no effect on correctness or disposition
```

This RFC defines meaning, direction, and policy ownership. It does not define a
universal binary record, global numeric registry, context-stack format,
secondary-failure array, privacy taxonomy, source-location scheme, diagnostic
transport, exact policy table, or concrete capacities. Those are
Specifications or separately justified tooling work.

The focused contracts fit RFC-002's import partial order as two narrow targets:
a dependency-free failure-fact leaf and an execution-correlation adapter above
that leaf. Neither target imports a runtime, backend, platform, driver, or
diagnostic implementation, and the execution contract does not import the
failure adapter. This placement resolves RFC-002 Question 2 for RFC-005 without
changing the shared boundary.

## Context

RFC-002 divides semantics, layout, render production, backends, display
targets, drivers, and transports. Each boundary can fail differently, while
Embedded Swift cannot rely on exceptions, rich strings, reflection, heap
allocation, or desktop logging. If every layer traps, retries, logs, or ignores
locally, product behavior becomes backend-specific and untestable.

RFC-004 owns cycle admission, semantic publication, frame lifetime, and the
synchronous handoff commit boundary. This RFC consumes those positions to
explain whether a failure aborts unpublished work, refuses frame handoff, or is
only backend-local health after a logical frame has committed. It does not
duplicate RFC-004's phase machine.

The concern remains separate from RFC-002 because explicit results versus
exceptions, layer-local versus composition-owned policy, and diagnostics
versus control flow are independent architectural alternatives with common
consequences for bounded execution.

RFC-002 owns the physical dependency direction that constrains this RFC. In
particular, a low-level producer must be able to report a failure fact without
importing the runtime merely to name a cycle or frame. Correlation with
RFC-004's execution identities is therefore an adapter responsibility, not a
property of the foundational fact.

## Requirements

### R1 — Explicit fallible outcomes

Fallible cross-layer contracts MUST return a structured success, expected
operational condition, or failure outcome. Platform exceptions MAY be adapted
at an integration boundary but MUST NOT be the common GiftUI mechanism.

### R2 — Fact, containment, and policy separation

A detecting layer MUST describe the condition and local work it could not
complete, perform any mechanical containment required by its contract, and
return the resulting outcome. It MUST NOT independently choose product-level
retry, fallback, capability disablement, runtime termination, or silent
continuation. A local response is allowed only when the detecting contract
lists it explicitly, bounds it, and proves that it preserves the reported
containment and affected scope.

### R3 — Layered disposition ownership

The owning coordinator MUST apply disposition required by the active operation
and RFC-004's publication or handoff position. When more than one safe product
response remains, the target composition MUST supply total bounded policy for
that choice. Composition policy may be specialized statically or supplied
by the integration, but MUST NOT override detecting-layer containment or mandatory
coordinator disposition.

### R4 — Diagnostics are non-authoritative

Diagnostic presence, filtering, formatting, delivery, loss, or sink failure
MUST NOT change semantic state, layout, render operations, capability results,
frame disposition, or failure policy.

### R5 — Preserve origin and context

Propagation MUST preserve stable origin, condition identity, and the smallest
affected scope the detecting contract can prove, sufficient for policy and
tests. Boundary context MAY be added in a bounded form but MUST NOT replace the
original cause or narrow its affected scope.

### R6 — Callback and interrupt isolation

An outcome from an approved asynchronous contract that is allowed to affect
Core MUST re-enter through its owning bounded sequenced admission contract and
MUST NOT mutate semantic state or invoke client handlers from a callback or
interrupt. Device, transport, compositor, and physical-presentation outcomes
after RFC-004's accepted handoff remain backend/integration-local; they MAY
feed local health, recovery, input gating, or optional diagnostics but MUST NOT
reopen the frame transaction.

### R7 — Publication-aware effects

A failure before complete semantic publication may invalidate that cycle's
unpublished work. A failure after publication MUST NOT roll back or replay the
published semantic revision. A failure before accepted frame handoff may abort
the candidate frame only before irreversible presentation output. A retryable
refusal after publication MUST follow RFC-004's bounded presentation-pending
recovery. Once irreversible output begins, responsibility has transferred and
the outcome is accepted; any later failure affects backend-local health,
recovery, presentation/input gating, or optional diagnostics only.

### R8 — Bounded profile-neutral meaning

Static targets MUST agree on portable condition identity,
containment, affected scope, transaction position, and allowed disposition. A
profile-specific or unknown containment value MUST map to the conservative
portable meaning rather than permit less-safe continuation. The common meaning
MUST be representable without heap allocation, strings, exceptions,
reflection, or unrestricted dispatch.

### R9 — Deterministic testability

Every first-party boundary MUST permit deterministic fault injection or an
equivalent fixture so outcome propagation and policy can be tested without the
full hardware matrix.

## Constraints

- Backpressure, no-change results, cache misses, superseded frames, and similar
  expected states must remain distinguishable from violated contracts.
- Some invariant violations may require an immediate trap if continued
  propagation would itself be unsafe; this is not ordinary product policy.
- Diagnostics may be omitted from a static release without changing behavior.
- Platform-native details must be normalized before core policy consumes them.
- This RFC does not define application-domain errors or a general telemetry
  system.
- The foundational failure-fact target must not import `GiftUI`, execution,
  runtime, layout, render, backend, platform, driver, OS/RTOS, HAL, capability,
  or diagnostic implementations. Fixed-width primitive representations may be
  refined by a Specification without changing that placement.
- The execution-correlation target may import only the foundational failure
  facts and RFC-004's focused execution contract. RFC-004's execution contract
  must not import the correlation target.

## Proposed Design

### Outcome categories

The common architecture distinguishes three semantic roles:

- **success:** the operation fulfilled its contract;
- **operational:** an expected bounded condition requires an explicit local or
  coordinating disposition but does not indicate a broken invariant;
- **failure:** the operation could not fulfill its contract and reports whether
  continued normal processing is safe for the affected scope.

Exact enum cases, severities, and numeric representation belong in a
Specification. The architecture requires only enough stable meaning to prevent
unknown or additional platform details from changing policy unpredictably.

### MVP containment and affected scope

The MVP uses one conservative portable containment distinction for failures:

- **contained:** the detecting contract proves that partial work is rejected
  or invalidated and that normal processing remains safe outside the reported
  affected scope; or
- **safety not proven:** the detecting contract cannot provide that guarantee,
  so normal processing MUST NOT continue for the reported affected scope.

An unknown or richer profile-specific value maps to **safety not proven**.
Diagnostics, platform detail, and product policy cannot upgrade it to
**contained**.

Affected scope remains a separate fact. The MVP needs only straightforward
architectural scopes: the local operation, the active cycle or candidate
frame, the owning component or integration, and the assembled runtime. A
Specification may choose compact names and representation, but it MUST NOT
report a scope narrower than the detecting contract can prove. The execution-
correlation adapter adds RFC-004 publication, frame, and handoff position; the
foundational fact does not import those identities.

The conservative MVP mapping covers these representative cases:

- a validated request, arithmetic, or bounded-capacity failure detected before
  publication is contained to its operation, cycle, or candidate frame when
  the contract discards all partial output;
- a synchronous handoff refusal is contained to the candidate frame only when
  the backend satisfies RFC-004's refusal and retention invariants, including
  making no irreversible presentation effect;
- a post-handoff device or transport failure is contained from Core and affects
  the owning presentation/input integration's local health; and
- broken state identity or lifetime, internal reentrancy, forbidden-phase
  mutation, or any similar invariant violation is **safety not proven** for the
  runtime unless its contract already proves before-effect rejection or
  deferral. If safe propagation itself is impossible, the detecting boundary
  may trap immediately.

Approved asynchronous facts and reentrant external input that enter through a
bounded sequenced admission contract are operational work, not invariant
failures. Exhaustion or corruption of that admission mechanism is reported as
its own outcome.

The MVP does not add finer severity rankings, recoverable invariant-violation
subclasses, rollback, nested semantic execution, or condition-specific
continuation rules. [FW-013](../future-work/fw-013-fine-grained-failure-containment-recovery.md)
preserves that possible refinement without weakening this RFC's current
direction.

### Propagation

An operation may short-circuit when it cannot produce a valid result. It
returns the original outcome toward the owner of the affected cycle, frame, or
integration operation. A boundary may annotate its own operation and stable
correlation identity within configured bounds.

Synchronous outcomes through frame handoff are handled within their active
RFC-004 boundary. An approved asynchronous operation whose outcome can affect
Core uses its own bounded admission contract. Post-handoff presentation
outcomes remain in the target integration and may produce optional bounded
diagnostics. No path grants a diagnostic sink, backend callback, or driver
interrupt direct semantic authority.

### Policy

Disposition has three owners, in order:

1. The detecting layer performs only contract-mandated mechanical containment,
   such as rejecting partial output, retaining no borrowed resource, and
   preserving the original failure fact.
2. The owning coordinator applies mandatory operation and transaction rules,
   such as keeping state dirty after failed derivation, aborting a candidate
   frame, or retaining the previous committed frame and routing state.
3. The target composition selects only among safe product responses that
   remain, such as marking an optional facility unavailable, quiescing the
   runtime, or invoking a platform fatal hook.

The first two stages are contract behavior, not configurable product policy.
Composition may select nothing weaker than the reported containment, affected
scope, and transaction position allow. It cannot manufacture missing semantic
support, reinterpret a violated invariant as success, silently fall back, or
retry unboundedly. Post-handoff presentation recovery and physical-input
gating belong to the target integration; composition may configure that local
policy but cannot use it to reopen a committed Core frame. RFC-006 owns
capability declaration and operational-state classification.

The following representative MVP table fixes the ownership boundary without
specifying exact Swift cases or policy APIs:

| Outcome | Detecting owner and position | Mandatory local response | Mandatory coordinator response | Remaining composition choice | Safety invariant |
| --- | --- | --- | --- | --- | --- |
| Admission storage exhausted | Admission boundary, before cycle membership | Reject the new fact or input and report bounded backpressure; do not overwrite admitted work | Preserve ordering and existing membership | Select only an admission action explicitly allowed by the contract, such as paced resubmission or declared loss | No overwrite, reordering, hidden drop, or immediate unbounded retry |
| Derivation or layout failure after admitted mutation, before semantic publication | State, reconciliation, or layout producer in the active cycle | Discard partial derived output and preserve the failure fact | Keep affected state dirty and request a later host-paced cycle under RFC-004 | No override of dirty recovery; composition may quiesce only when safety is not proven or continued service is not acceptable | Do not roll back or replay admitted mutations, actions, or side effects |
| Render storage exhausted after admitted mutation, before semantic publication | Render producer preparing the candidate frame | Discard partial frame-local output | Keep affected state semantically dirty and request a later host-paced cycle under RFC-004 | No override of dirty recovery; composition may quiesce only when safety is not proven or continued service is not acceptable | No partial handoff, silent allocation fallback, mutation/effect replay, or immediate unbounded retry |
| Backend retryably refuses synchronous handoff | Backend during `offer`, before acceptance and before irreversible presentation output | Retain no frame data or borrowed resource, make no irreversible presentation effect, and return the normalized outcome | Abort the candidate frame, retain the previous committed frame and routing state, mark the latest published revision presentation-pending, and request a separately paced opportunity | Supply finite pacing and attempt limits; on exhaustion, treat the required facility as unavailable and quiesce affected interaction | Recovery rederives current state; refusal cannot commit, retain, replay, or synchronously retry the offered operation stream |
| Backend non-retryably refuses synchronous handoff | Backend during `offer`, before acceptance and before irreversible presentation output | Retain no frame data or borrowed resource, make no irreversible presentation effect, and return the normalized outcome | Abort the candidate frame and retain the previous committed frame and routing state | Treat the required facility as unavailable and quiesce affected interaction, or invoke the target fatal hook | Terminal refusal cannot leave an apparently interactive stale UI |
| Device or transport fails after accepted handoff or after irreversible output begins | Presentation/input integration, after responsibility transfer | Consume or safely drain any active borrowed stream, update bounded local health, preserve presentation/input coherence, and gate stale physical input | Commit or preserve the committed Core frame; do not reopen it | Configure bounded integration-local recovery or treat the required facility as unavailable | Post-handoff failure cannot be reclassified as refusal, roll back semantics, invoke client actions, or alter Core frame disposition |
| Failure reports **safety not proven** for runtime scope | Boundary detecting an invariant failure; any phase | Trap immediately if safe propagation is impossible; otherwise preserve and report the failure | Prevent normal processing from continuing for the affected runtime scope | Quiesce or invoke the target fatal hook; continuation is not an allowed choice | Diagnostics or policy cannot upgrade the failure to **contained** |

### Diagnostics

A diagnostic is a bounded observation derived from an outcome or other event.
It is separate from both the outcome path and current operational health:

- every correctness-relevant outcome follows its typed propagation path even
  when diagnostics are disabled or filtered;
- integration health is explicit bounded state or counters owned by that
  integration and is not inferred from a possibly lossy diagnostic history;
  and
- diagnostics are an optional projection for logging, debugging, tests, or
  host tooling and never determine correctness or health.

A debug target may project every normalized outcome and selected
health transition. A production target may omit diagnostics or
select only configured categories before records are created. A sink may then
apply additional filtering by category, origin, transaction position, or
severity and may discard, buffer, stream, count, or symbolize the result.
Severity alone is not the portable disposition model: a low-severity
operational condition may be important for health analysis, while a serious
but contained frame failure may still permit safe runtime continuation.

Diagnostic selection, filtering, saturation, or sink failure MUST NOT suppress
an outcome, change integration health, or alter a disposition. This RFC does
not require either a critical-only stream or a universal all-event stream, and
it does not require a shared `GiftUIServices` package or global diagnostic
framework. FW-009 preserves that possible generalization.

### Placement in RFC-002's import partial order

The candidate maintained targets are:

- `GiftUIFailureCore`, which owns normalized origin, condition identity,
  outcome category, affected scope, and the invariant-safety seam; and
- `GiftUIFailureExecution`, which combines a `GiftUIFailureCore` fact with the
  applicable RFC-004 cycle, frame, phase, handoff, and publication position.

The names are candidates; the ownership and arrows are architectural. An
arrow means "depends on":

```text
target host / composition policy
    |-> runtime profile -------> GiftUIFailureExecution
    |                                |-> RFC-004 execution contract
    |                                \-> GiftUIFailureCore
    |-> GiftUIBackend ---------> GiftUIFailureExecution
    |-> integration adapter ---> GiftUIFailureCore
    \-> optional diagnostics --> GiftUIFailureCore

driver / transport / HAL -----> GiftUIFailureCore
```

The target that first knows both an execution identity and a lower-layer fact
creates the correlated envelope. A driver or transport therefore reports a
core fact to its owning integration adapter; it does not import execution,
runtime, or backend modules. The Static runtime and `GiftUIBackend` already sit
above the RFC-004 execution contract in RFC-002, so importing the correlation
adapter adds no upward edge. The execution contract remains usable without the
failure modules and no cycle is created.

Composition-owned policy is an implementation supplied by the target host. A
narrow policy protocol may live with `GiftUIFailureExecution`, because its
inputs are correlated outcomes, but that target neither selects nor imports a
product policy. Optional diagnostic adapters are consumers of core or
correlated facts. Failure correctness never imports or depends on those
adapters.

This placement preserves RFC-002 B15: foundational facts can originate at any
operational layer, while publication-aware disposition through handoff is
performed only after correlation at the runtime/frame boundary. After handoff,
B16 keeps presentation/input coherence inside the target integration and this
RFC supplies only optional diagnostic observation. It also preserves B2: the
host assembles policy and optional diagnostics without exporting new portable
semantics.

## Module Responsibilities

| Owner                                      | Responsibility                                                                                                                                         | Must not own                                                                 |
| ------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------- |
| `GiftUIFailureCore` candidate leaf         | Portable outcome meaning, origin, affected scope, and stable condition identity                                                                        | Execution identity, product policy, or rich diagnostic formatting            |
| `GiftUIFailureExecution` candidate adapter | Correlate a core fact with RFC-004 execution and publication context; expose the narrow residual policy input seam                                     | Runtime/backend implementation or selected product policy                    |
| Detecting layer                            | Validate its contract, perform contract-mandated mechanical containment, and report a structured fact                                                 | Cross-product retry, fallback, capability, quiescence, or fatal choice       |
| Runtime/frame coordinator                  | Attach publication/frame/handoff context, apply mandatory transaction disposition, retain only latest-revision presentation-pending intent after retryable refusal, and route any remaining product choice | Platform-specific error interpretation, refused-payload retention, or post-handoff presentation recovery |
| Presentation/input integration             | Own explicit bounded post-handoff device health, recovery, and physical-input gating; optionally project diagnostics                                 | Reopen a committed frame, mutate semantics, or invoke client actions         |
| Target composition                         | Select total bounded policy only for remaining safe product choices and assemble the optional diagnostic projection                                  | Override local containment, mandatory coordinator disposition, or capability support |
| Diagnostic adapter/tooling                 | Select, filter, consume, count, buffer, stream, or symbolize bounded observations                                                                      | Correctness, health authority, semantic mutation, or disposition authority   |

## Public API Impact

Portable views should not normally handle framework-internal failures.
Host-facing and integration APIs may expose structured cycle, frame, startup,
or component outcomes when the caller can act meaningfully. Exact result
types, access control, error identifiers, and adapter conveniences belong in
Specifications.

## Capabilities Impact

RFC-006 owns capability support and the distinction between immutable
declaration and mutable health. Failure policy may react to operational loss,
but cannot mutate the meaning of an effective capability or silently degrade
required semantics. Missing required capability remains a configuration
validation problem rather than a diagnostic choice.

## Backend Impact

Backends normalize command, resource, and handoff outcomes synchronously. A
pre-handoff failure propagates toward the frame coordinator. After accepted
handoff, the backend/integration owns bounded downstream health, recovery, and
presentation-coupled input gating; it may emit optional diagnostics but does
not report a Core frame outcome, invoke actions, or roll back semantic state.

## Static / Embedded Impact

Static implementations may use tagged values, out-parameters, fixed slots, or
specialized generic policy. Diagnostic projection may be removed at build
time, restricted to configured categories before record creation, or stored in
a small bounded ring. The common contract requires deterministic exhaustion
and no mandatory allocation, strings, exceptions, reflection, runtime
registry, or all-event stream. Splitting facts from execution correlation also
prevents low-level firmware modules from linking execution metadata or
diagnostics that they do not use.

## Performance

Failure-free paths should pay only bounded outcome checks and correlation
cost. Diagnostic selection and formatting are not part of the correctness-
critical path, and disabled categories should not require full record
construction. Specifications must measure outcome propagation, mandatory
coordinator disposition, residual policy dispatch, diagnostic projection and
saturation, approved asynchronous Core admission where present, and backend-
local post-handoff health/input gating for each selected target.

## Memory / Binary Size

Specifications must budget the chosen outcome representation, correlation
records, any approved asynchronous admission queue, bounded context, backend-
local health/input-gating state and counters, optional diagnostic selection and
storage, and policy code. Rich host descriptions and symbolization may live
outside firmware. This RFC does not require a global registry, universal
sidecar, or storage sized for all events.

## Alternatives

### Exceptions throughout the core

Exceptions provide familiar control flow and unwinding but do not form a
common Embedded Swift or asynchronous completion contract.

### One fixed architecture-wide response per outcome

A fixed table is small and deterministic, and this RFC uses fixed responses
where containment or transaction invariants permit no choice. Extending that
table to product consequences is too rigid: a reusable layer does not know
whether a facility is required or which fatal action a target supports.

### Composition policy for every non-success outcome

Routing every outcome directly to one composition policy creates one visible
decision point. It also forces product policy to understand partial buffers,
borrowed resources, dirty state, and handoff mechanics that belong to the
detecting contract or transaction coordinator.

### Independent subsystem policies

Per-subsystem policy interfaces offer local flexibility but allow equivalent
conditions to receive inconsistent product dispositions. They also spread
whole-product policy across modules and complicate cross-target conformance.

### Global error callback

A callback centralizes reporting but leaves ordering, lifetime, reentrancy,
thread context, and transaction position ambiguous.

### Diagnostics as control flow

Using logging success or severity to decide correctness makes behavior depend
on observability configuration and is invalid for optional diagnostics.

### Critical-only diagnostics as the common contract

Emitting only critical records reduces production cost, but "critical" is a
consumer and product classification rather than the portable safety model. It
also removes contained operational evidence useful for debugging and health
analysis. A target may select such a projection, but it is not the universal
diagnostic contract.

### Emit every diagnostic record and filter only at the sink

This gives host tooling maximum visibility, but requires every target
to construct and transport records that may immediately be discarded. It is a
valid target configuration, not a portable requirement for constrained static
builds.

### One rich universal error object

This maximizes desktop context but imposes allocation, strings, schema, and
storage costs that are not justified as the common static representation.

## Rejected Approaches

The proposed MVP direction rejects exceptions as the common failure
mechanism, one universal product response for every outcome, composition
policy for every non-success outcome, independent subsystem product policies,
global error callbacks, diagnostics as control flow, and one mandatory
diagnostic-volume policy. Those approaches either do not fit the static
profile, place mechanical containment or transaction invariants under product
policy, permit cross-target disposition drift, or make correctness depend on
optional observation.

A rich universal error object and durable cross-build numeric identity are
also rejected for MVP because no current consumer justifies their storage and
compatibility costs. FW-012 preserves durable identity for reconsideration
when a concrete cross-build consumer exists.

## Compatibility

Existing throwing or callback-based APIs may be adapted at platform boundaries.
Existing static status enums may map to the approved portable meaning. The
proposed MVP contract preserves typed source-level failure identities and
their meaning through shared conformance fixtures, but it does not promise
that a numeric representation keeps the same meaning across different builds
or software versions. MVP code must not persist, transmit, or externally
symbolize such a number as though it were a durable identifier. A future
cross-build consumer would require an explicitly versioned compatibility
contract; [FW-012](../future-work/fw-012-durable-failure-identity-compatibility.md)
preserves that post-MVP question. The MVP does not establish a serialized error
ABI, numeric registry, or telemetry schema.

## Testing Strategy

- Fault-inject every first-party boundary and preserve origin, transaction
  position, and correlation through propagation.
- For representative state, layout, render-production, bounded-capacity, and
  handoff faults, verify that a **contained** result discards partial work and
  leaves normal processing valid outside its reported scope.
- Inject an unknown or richer profile-specific containment value and verify
  every target maps it to **safety not proven** for the same affected scope.
- Verify broken state identity or lifetime and uncontained internal
  reentrancy or forbidden-phase mutation cannot resume normal runtime
  processing; a boundary may claim containment only with a fixture proving
  before-effect rejection or deferral.
- Verify diagnostics enabled, disabled, saturated, or failing produce the same
  semantic and presentation outcomes.
- Exercise each representative disposition-table row and verify the detecting
  layer performs only its mandatory containment, the coordinator applies the
  required transaction effect, and composition sees only any remaining safe
  product choice.
- Verify a refused handoff made no irreversible presentation effect. After a
  retryable refusal, verify latest-revision presentation intent is coalesced
  and rederived without effect or payload replay; after exhaustion or terminal
  refusal, verify required presentation becomes unavailable and affected
  interaction quiesces.
- Inject a device or transport failure after irreversible output begins and
  verify it cannot be reclassified as refusal or reopen the frame transaction.
- Compare critical-only, all-selected-outcome, and category-filtered diagnostic
  projections. Verify they produce identical outcome propagation, health
  state, coordinator disposition, and composition-policy inputs.
- Drop diagnostic health-transition records and verify an explicit health
  query or counter still reports the current backend/integration state.
- Compare policy inputs across targets and dispositions for equivalent
  faults.
- Test every separately approved asynchronous Core contract for interrupt-safe
  bounded admission, late facts, and duplicate facts.
- Inject post-handoff display and transport failures and verify they affect
  only backend-local health/recovery, physical-input gating, and optional
  diagnostics rather than Core frame disposition.
- Saturate every selected outcome/context/diagnostic store and verify its
  deterministic behavior.
- Add target-graph and import tests proving `GiftUIFailureCore` is a leaf,
  `GiftUIFailureExecution` imports only the core and execution contracts, the
  execution contract does not import failure, and drivers do not import the
  correlation adapter.
- Keep host, cross-build, simulator, and connected-hardware evidence distinct.

## Risks

- A minimal outcome may be too weak for useful policy; require concrete fault
  fixtures before freezing the Specification.
- A rich common record may impose unnecessary static cost; keep descriptions
  and symbolization out of the portable hot path.
- Product policy may become semantic divergence; restrict it to dispositions
  allowed by the detecting contract and publication position.
- Diagnostic volume may exceed bounded storage or transport capacity; permit
  source selection and sink filtering while keeping loss independent from
  outcomes and explicit health.
- A severity-only filter may hide useful contained operational evidence; keep
  category, origin, and transaction position available to configured
  diagnostic projections.
- RFC-004 and RFC-006 may change shared terminology; reconcile the coordinated
  drafts before approval.
- A monolithic failure target could pull execution context into drivers or
  diagnostics back into correctness paths; retain the two-target ownership
  split and enforce it with import tests.
- Conservative containment may stop a component or runtime in a case that
  future evidence could prove recoverable. This is an accepted MVP simplicity
  cost; FW-013 preserves finer classification and recovery work.

## Open Questions

No architectural question remains open in the approved direction.
The portable safety meaning uses conservative containment plus affected scope;
the MVP makes no cross-build numeric-stability promise; and the representative
disposition table assigns mandatory containment to the detecting contract,
mandatory transaction effects to the owning coordinator, and only remaining
safe product choices to target composition.

Diagnostic projection is also separated from that disposition path. Targets
may select critical-only, all-selected-outcome, or category-filtered
observation without changing typed outcome propagation or explicit operational
health. These approved architectural choices are extracted into accepted
ADRs.

Record widths, packing, context depth, secondary-failure capacity, privacy
fields, source locations, formatting, sink representation, and target budgets
are Specification or tooling concerns after the architectural model is chosen.

## Deferred and Follow-up Work

No current blocker is hidden in deferred work. A generalized shared diagnostic
Service is preserved by
[FW-009](../future-work/fw-009-shared-delegated-service-foundation.md); current
MVP failure semantics require only an optional consumer-specific observation
seam.

[FW-012](../future-work/fw-012-durable-failure-identity-compatibility.md)
preserves the alternatives for stable numeric identifiers, versioned
catalogues, and durable registries. They remain outside MVP because no current
tool, persisted record, or device protocol requires a failure identifier to be
interpreted across builds. Revisit the item when an accepted post-MVP need
introduces such a consumer; the future design must then pass the normal
Proposal, RFC, ADR, and Specification gates as applicable.

[FW-010](../future-work/fw-010-backend-transport-submission-retry.md)
tracks post-handoff recovery for a specific display and transport.
Health reporting, input gating and safe release remain mandatory.

[FW-065](../future-work/fw-065-secondary-frame-failures.md) preserves the
earlier multi-cause reporting option. Revisit when a missing secondary
cause demonstrably impedes diagnosis or a permitted client decision.

[FW-013](../future-work/fw-013-fine-grained-failure-containment-recovery.md)
preserves possible relaxation of the conservative MVP safety rule, finer
affected scopes, recoverable invariant subclasses, additional internal
reentrancy cases and specialized recovery. The post-MVP Q02 decision above
only covers safe rejection at the public Host boundary. The broader
changes are outside MVP because the simple
containment-plus-scope model handles the required faults safely and no current
Signal Analyzer or target-validation requirement needs more availability.
Revisit only when concrete evidence shows that the conservative rule prevents
an accepted behavior or availability requirement.

## Decision Summary

The RFC-013 companion amendment above adds a candidate decision for later
extraction/amendment; existing ADRs are unchanged. Its open review points remain
explicit above and in RFC-013, independently of the retained baseline below.

This approved RFC is recorded by accepted ADRs for:

1. explicit bounded cross-layer outcomes with profile-neutral conservative
   containment, affected scope, source-stable identity, and no MVP promise of
   cross-build numeric stability;
2. layered disposition: contract-mandated detecting-layer containment,
   mandatory coordinator transaction effects, and composition-owned selection
   only among remaining safe product choices;
3. diagnostics as optional filtered non-authoritative projections distinct
   from explicit operational health, approved
   asynchronous Core outcomes as sequenced input, and post-handoff
   presentation failures as backend-local operational state.

## References

- [PROPOSAL-003](../proposals/proposal-003-giftui-mvp-architecture-establishment.md)
- [RFC-002](rfc-002-giftui-mvp-layered-architecture.md)
- [RFC-004](rfc-004-run-cycle-and-frame-transaction.md)
- [RFC-006](rfc-006-capability-system-architecture.md)
- [FW-012](../future-work/fw-012-durable-failure-identity-compatibility.md)
- [FW-013](../future-work/fw-013-fine-grained-failure-containment-recovery.md)
- [GiftUI MVP Scope](../iterations/iteration-001-mvp.md)
- [GiftUI Vision](../VISION.md)
- [GiftUI Principles](../PRINCIPLES.md)
- [GiftUI Framework Proof-of-Concept Specification](../engineering/POC_HISTORICAL_BASELINE.md) — legacy evidence only
