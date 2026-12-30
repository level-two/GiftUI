---
id: RFC-006
feature: capability-system
title: GiftUI Capability System Architecture
status: draft
authors:
  - Yauheni Lychkouski
created: 2026-08-15
updated: 2026-12-30
proposal:
  - PROPOSAL-007
  - PROPOSAL-004
related_rfcs:
  - RFC-013
  - RFC-002
  - RFC-004
  - RFC-005
  - RFC-007
related_adrs:
  - ADR-001
  - ADR-010
  - ADR-016
  - ADR-017
  - ADR-018
  - ADR-019
  - ADR-020
related_specs:
  - SPEC-004
  - SPEC-014
  - SPEC-015
related_future_work:
  - FW-006
  - FW-007
  - FW-008
  - FW-014
  - FW-015
  - FW-018
  - FW-050
  - FW-051
  - FW-068
  - FW-069
related_explorations: []
related_spikes:
  - SPIKE-001
  - SPIKE-002
supersedes: []
superseded_by: []
target_milestone: MVP
---

# RFC-006: GiftUI Capability System Architecture

## Static integration

**Post-MVP draft amendment · 27 December 2026.** The maintainer narrowed
the [Host matrix](rfc-013-external-application-and-backend-integration.md#static-runtime-scope)
to one Static runtime to simplify integration. The earlier MVP profile comparisons at `7fdf9549` in this file
retain their original scope. The new Host uses cross-target checks on macOS, Pi 1 ARMv6 and nRF52840.

Compare resolution and rejection for equivalent inputs on the three targets. Keep all four raster contribution roles, even though the number of target configurations changes. Review SPEC-004 and its fixtures. See the
[transition record](../reviews/rfc-013/q06/static-runtime.md) for owner
review before any change to approved contracts.

## Resolution and evaluation amendment — 2026-12-23

**Maintainer direction for RFC-013, Q03 and Q04.** Keep
`GiftUICapabilities` as the independent owner of the vocabulary and rules
for two operations. The [Host contract](rfc-013-external-application-and-backend-integration.md#capabilities-impact)
owns when they are invoked and which validated inputs reach them.

| Operation | Inputs and decision | Lifetime |
| --- | --- | --- |
| **Capability Resolution** | Apply mandatory stack requirements to owner contributions and explicit policy. Check technical compatibility before preferences. Produce an effective selection with bounds or a typed reason for absence. | Assembly Validation is the single caller during Host assembly. An earlier validation failure makes zero calls. A successful selection stays fixed for the assembled session. |
| **Requirement Evaluation** | Evaluate explicitly permitted alternatives against the snapshot and their validated workloads and resources. | During assembly select for every declared use or fail the assembly. Report substitutions. Changing application navigation never triggers another selection. |

Each component declares its own facts through an adapter. No contributor
can establish an end-to-end guarantee alone. Host Core consumes the validated
configuration and handles operational outcomes. Busy, disconnection and
failure leave the capability snapshot unchanged. A rejected candidate
eliminates just that implementation. A declared need with no conforming
implementation prevents the session from becoming active.

**Maintainer decision on supplier scope · 2026-12-23.** GiftUI owns the
capability catalogue and each family's definition. A supplier can implement
a defined role and provide values through its existing contract. A provider
package cannot add or extend a family, introduce a field or role, change
resolution rules or register entries in the official snapshot. Adding a
family requires a GiftUI vocabulary decision supported by fixtures.
Supplier-defined families are deferred to [FW-050](../future-work/fw-050-provider-defined-capability-families.md).

**Composition direction for review.** Seek one declaration and composition
model across GiftUI-defined typed families. A family defines its roles, multiplicities,
compatibility rules, effective bounds and reasons for absence. A component
may supply several roles. A new implementation of an existing role should
require no change to the resolver. The [composition review](../reviews/rfc-013/q03/capability-composition.md)
tests whether independent facts can be combined without claiming support
across incompatible paths.

These are post-MVP design decisions and a proposal for the general mechanism.
The four roles of `rasterPresentation` remain the only implemented catalogue
under SPEC-004. The representation, cross-family constraints and public API
remain open. [FW-008](../future-work/fw-008-generalized-component-traits.md)
continues to cover generalized discovery and extensibility. This amendment
does not change accepted ADRs or Specs.

**Q04 · 29 December 2026.** Under [application independence](rfc-013-external-application-and-backend-integration.md#application-independence),
the resolver needs no client identity. The [operation set check](../reviews/rfc-013/q03/client-composition.md#проверка-независимости-от-analyzer)
confirmed that SPEC-004 requires all five operations even for a UI without
lines. Preserve this stack requirement and SPEC-014 adapter coverage.
UI alternatives cannot relax it. The maintainer deferred any change
to the minimum pending a concrete compatibility or resource constraint.

### Q04 composing requirements

**Maintainer decision · 2026-12-26.** The declared order determines
preference among explicitly permitted alternatives. Select the first matching both the
semantic requirements and its own validated workload. The [four decisions](../reviews/rfc-013/q04/README.md#четыре-решения-для-rfc)
also settle the endpoint handoff, optional probes and mixed failure priority
for the draft. Existing ADRs and specifications remain in force.

The [Q04 review](../reviews/rfc-013/q04/README.md) distinguishes three
decisions. Their ordering has different meanings.

| Decision | Who supplies the order | What may change |
| --- | --- | --- |
| Resolve a configured stack | GiftUI applies the family rules and the product's permitted set and preferences | Select a technically complete path once. Contributor registration order is immaterial. |
| Evaluate one declared use | The chosen component defines its permitted implementations in documented order. | Choose the first complete, jointly admissible variant for this workload. Never rank unrelated uses against one another. |
| Explain a rejection | The owner of the failed check supplies the reason | Preserve the first mandatory failure. For a rejected use keep the reason for each permitted variant in declared order. |

**Stack selection.** A condition that must influence the winning realization
belongs in the mandatory inputs before applying preferences. Consider full
and tiled output. If only tiled can meet a required submission bound, a
preference for full output cannot make it eligible. The first use in
traversal order receives no priority over other uses. If the
current vocabulary cannot express a restriction, [Host validation](rfc-013-external-application-and-backend-integration.md#independent-endpoint-validation)
must reject a mismatched endpoint. It cannot try another realization.

**UI implementation selection.** Use a finite ordered list of alternatives. Every
condition within one alternative must hold on the same compatible path and
the same validated workload. In particular, "hardware scroll" and "touch"
may both be available separately while the binding cannot map touches to
the scrolled region. Such a path fails a combined request. For this fixture,
express the requested scroll region, hardware behavior and any required
pointer-coordinate agreement together. Redraw is a separately declared UI
implementation with its own workload, never a capability inferred from
missing hardware. This exercise introduces no public scrolling API.

For this example keep the joint guarantee with the scroll behavior. The
adapter describes the addressable region and available translation. The
input binding supplies evidence that observations can be mapped to that
region at the eligible revision. The family can then distinguish display-only
scroll from scroll with consistent pointer mapping. Neither a coordinate
transform nor a capability result can authorize an input event. The target
gate and Execution still enforce SPEC-009. If a second behavior needs the
same joint rule, review shared ownership with a second fixture before
generalizing. No supplier-defined family is required.

The capability owner checks the semantic conditions and applies the declared
order. The assembly owner checks capacities and resources, supplying bounded
eligibility evidence for the corresponding variants. Keep runtime objects
and device handles outside `GiftUICapabilities` per ADR-019. A valid choice
requires both answers for the **same** variant. Skip a preferred but
over-budget variant if a later permitted one passes. Return no choice if
none passes. Missing or stale evidence never counts as success. The
application controls navigation within its root view.

**Alternative rejected for this scope · 30 December 2026.** Returning all
eligible variants for a late client choice would duplicate selection and
make product code responsible for matching graphics implementations to
validated uses. The stack selects one implementation for every declared use or fails
setup. A lower-ranked permitted choice is a successful selection with a
notice identifying the preferred path, actual choice and limiting reason.
Failure to meet a strict constraint cannot be downgraded to a notice.
The selected order makes the choice reproducible. A fixed-size scan visits at most
the declared variants and their conditions. Validate separately any permitted
overlap during transitions. Static storage and execution costs require
measurement before approval.

**Q04 maintainer decision · 2026-12-29.** Check compatibility and aggregate
limits for each declared combination. Skip an incompatible or unverified
combination and consider later permitted alternatives in order. Never
allocate a contested resource by traversal order. If none passes, report
the failure within the declared alternatives. Automatic construction and
ranking of additional combinations are deferred to
[FW-007](../future-work/fw-007-cost-aware-capability-planning.md#competing-uses-at-assembly).
This leaves fixed per-use choices and the single stack resolution intact.

### Q04 mixed failure precedence

Keep the raw-input adapter, the typed resolver and ordered assembly checks
separate. For constructible inputs follow [SPEC-004 Error Handling](../specs/spec-004-capability-contribution-and-resolution.md#error-handling),
including insufficient workspace before producer mismatch. The overview in
[Behavior](../specs/spec-004-capability-contribution-and-resolution.md#behavior)
lists those checks in the opposite order. Align the overview in owner review.

**Maintainer decision · 2026-12-26.** With full output one byte short and technically
valid tiled output forbidden by policy, Behavior points to a policy error.
The ranked reasons, current resolver and existing tests return raster
capacity. [The mixed failure experiment](../reviews/rfc-013/q04/README.md#смешанный-отказ)
reproduces both orders. Keep raster capacity as the primary reason per
Error Handling. Explain the excluded tiled path separately in diagnostic
evidence. With only a technically valid but disallowed tiled candidate,
the primary reason remains policy. Align Behavior with this distinction
during SPEC-004 review. Diagnostics never change the typed outcome. The alternative gives
policy precedence whenever a technical path exists. That changes a typed
outcome and requires explicit review of fixtures and downstream failure
mapping. Neither interpretation permits selecting a forbidden path.

### Q04 adaptive and strict components

**Maintainer decision · 2026-12-26 · Option A.** Select component
implementations once at Host assembly. The same choice holds for each
declared use throughout that Host's lifetime. Different uses can have
different choices. Changing an implementation requires a new assembly.

**Maintainer decision · 2026-12-29 · Option C for declarations.**
The component defines the required behavior and ordered alternatives.
[Frontend](rfc-002-giftui-mvp-layered-architecture.md#portable-ui-declarations)
prepares their requirements, supplemented where needed by application
and supplier guarantees. Composition binds each alternative to its own
workload evidence. GiftUICapabilities evaluates the resulting bounded
data against the immutable stack result. It never inspects View types,
executes a body or interprets domain data. An unknown requirement cannot
be treated as zero demand. Exclude only choices that lack necessary
evidence and preserve the declared order among eligible choices.

**Illustrative scroll fixture.** A generic
`ScrollView` offers ordered, behaviorally equivalent implementations.
The component can prefer hardware scrolling where the whole path supports
the requested region, axis, clipping and pointer mapping. Otherwise it can
use a permitted redraw implementation within its own validated budget.
Adopting the component adopts this documented policy. Only the stack
selects the implementation. "Best" means first eligible under the
policy. Measured cost optimization remains outside this rule.

`HardwareScroll` would require hardware support. A specialized
`VerticalHardwareScroll` would additionally make the axis visible in the
type. An incompatible request rejects that use without silent redraw.
These are different constraints on one behavior. They do not each create
a capability family, resolver, supplier extension or platform import.
Frontend describes the alternatives. GiftUICapabilities evaluates them
against the frozen snapshot and matching eligibility evidence. Backend
realizes the admitted behavior. No view interrogates drivers or reruns
stack resolution. See the [shared limit case](rfc-013-external-application-and-backend-integration.md#ui-requirements-and-conditional-use).

### Q04 public result proposal

**Q04 reporting · 30 December 2026.** At `5c6736ca` the draft considered
a public façade for the results below. The maintainer chose option C and
deferred its design to [FW-069](../future-work/fw-069-capability-inspection.md) with the
first consuming tool. Keep these distinctions inside the stack. The
integration communicates [setup outcomes](rfc-013-external-application-and-backend-integration.md#declared-needs-and-setup-outcomes).
No new public query or inspection operation is needed for these checks.

| Question | Bounded answer | Authority |
| --- | --- | --- |
| What does this stack support? | Effective behavior and bounds or a typed reason for absence | A read-only observation. A single supported behavior cannot admit a workload. |
| Which declared variant fits? | The first eligible variant in declared order, with notice of substitution, or failure if none fits | Evaluation of the declaration against the checked composition. A saved answer grants no right to execute. |
| Can this workload run now? | Admission or a rejection for this request, including stale bindings or an invalid session phase | The [session boundary](rfc-013-external-application-and-backend-integration.md#ui-requirements-and-conditional-use) checks current authority. No resolver call. |

The adaptive component uses its fixed selection internally. Preserve the
limiting reason and role for a reported substitution or failure. The
integration identifies the actual binding. A stale binding cannot be reported
as missing hardware.

## Capability scope clarification — 2026-12-23

The [client composition decision](rfc-013-external-application-and-backend-integration.md#client-composition-and-declarative-ui)
clarifies the target-host terminology in Context. The original boundary
kept target identity out of portable UI. Preserve it when a client replaces
a concrete data source. The client declares UI needs through components.
GiftUICapabilities evaluates their permitted alternatives against the UI
stack. No domain component discovery, repository health probe or use-case
selection belongs in that process. Verify that changing a data provider
alone leaves resolution unchanged for identical UI inputs. A changed
workload or shared-device constraint still requires validation. SPEC-004
and SPEC-015 remain authoritative pending owner review.

## RFC-013 companion amendment — 2026-11-28

**Draft amendment, reopened by explicit maintainer instruction:** “you can
proceed with updating other related RFCs - putting them into draft state.”
The maintainer separately directed that related ADRs remain unchanged until
RFC acceptance. The prior approved revision
is recoverable with `git show 87490c93f792170891a21fad8446c8e93639bb33:docs/rfcs/rfc-006-capability-system-architecture.md`.
The new draft does not revoke accepted ADRs or change approved Specs. Those
remain the implementation authority. This amendment is post-MVP under accepted
PROPOSAL-007, not an expansion of the historical MVP milestone below.

### Immutable stack capabilities and UI requirements

**Q04 · 30 December 2026.** Following the [root view decision](rfc-013-external-application-and-backend-integration.md#root-view-and-navigation),
apply the rules below to uses in the application hierarchy. Screen requests
in the earlier example at `d6678549` coupled requirement evaluation to
navigation even for a nested feature. The [setup rule](rfc-013-external-application-and-backend-integration.md#declared-needs-and-setup-outcomes)
now covers all declared needs before activation.

Use the smallest fixture-driven vocabulary for the hardware scroll and
redraw example. `GiftUICapabilities` owns resolution and evaluation of
declared alternatives. The integration reports the setup outcome. Portable
UI receives no runtime graphics query or re-export of resolver types.
The tool-facing projection belongs to [the deferred option](#q04-public-result-proposal).

Acquire needed platform facts outside pure Host validation. The product/platform
binding owns side effects and synchronous cleanup; pass owned immutable facts
to Assembly Validation. Resolve the assembled stack once before Host
activation. Unresolved required facts prevent activation; operational health and
busy status do not mutate the frozen snapshot. Record configured inputs separately
from physical unit/probe/session observations. No live re-resolution is introduced.

For a fixed region-write adapter, compare separate application requirements.
Strict hardware scrolling prevents activation. A component accepting redraw
can run together with independent content if the combined workload fits.
Report the substitution. Changing branches and reporting the outcome
never trigger another resolution. See the [A/B/C review](../reviews/rfc-013/q04/README.md#проверка-наборов-требований)
for the change from the earlier same-session example.

A union of controller and adapter flags overclaims support. A Host-wide
`scrollMode` erases per-use requirements. Verify one resolution per assembly
reaching that stage, probe cleanup and refusal when the only permitted
alternative exceeds the budget. Check application/tool agreement with FW-069.

The original one-family MVP catalogue below is retained as historical rationale;
this post-MVP amendment proposes a narrowly scoped extension. ADR-017–020 and
SPEC-004 remain authoritative until the later acceptance/amendment steps.
RFC-006 owns vocabulary/resolution; RFC-013 owns Host admission/publication;
RFC-002 owns import placement. Each evaluates its boundary without treating a
sibling draft as authority. Review the minimal vocabulary and setup outcome
boundary under Q04 before declaring the amendment approved.

[Maintainer answers and amendment routing](../reviews/rfc-013/answers-and-companion-amendments.md)
record the current review scope. The retained sections below describe the
prior design; where this amendment proposes a difference, it remains a candidate
until RFC review, ADR acceptance and the affected Spec gates.

## Summary

This RFC is the independently governed capability decision cluster authorized
by PROPOSAL-004. It proposes that GiftUI distinguish:

1. structural build selection — which implementation families exist;
2. semantic capability resolution — what behavior the assembled stack can
   promise under explicit constraints; and
3. operational state — whether an already configured facility is currently
   healthy or able to accept work.

The MVP architecture is catalogue-first. A capability family may enter the
implemented system only when a Signal Analyzer or target-validation fixture
demonstrates a real semantic difference or quantitative constraint. The RFC
does not authorize a general Trait framework, optimizer, plugin registry,
mutable capability store, or speculative feature catalogue.

The minimum catalogue contains one host/framework-facing family:
`rasterPresentation`. It validates that the assembled render producer, raster
realization, surface/display submission path, and resource policy can together
present the Signal Analyzer's required opaque render vocabulary at the target
extent. No single contributor can establish that result, so the reference
fixtures demonstrate a real need for shared resolution rather than direct
component-local configuration. The foundational `GiftUICapabilities` target
owns only capability-specific values and pure resolution and fits RFC-002's
partial order without an upward import.

**Q03 · 29 December 2026.** [Construction dependencies](rfc-013-external-application-and-backend-integration.md#construction-dependencies)
belong to composition. Removing the mandatory graph representation from
the draft leaves the resolver's typed contributions and their cardinality
intact. An earlier storage failure still prevents resolution. An admitted
resolution runs once. The existing graph stage remains mandatory under
ADR-038 and SPEC-015 until amended.

Full Signal Analyzer startup validation requires two distinct checks.
RFC-002 B2 covers the selected composition, contracts and capacities.
RFC-006 resolves the single `rasterPresentation`
family and rejects an incompatible presentation path. Passing capability
resolution does not replace B2 structural validation. Input, observable state,
and every required component do not become additional Capability families
merely because startup must validate their presence or configuration.

The approved direction uses RFC-004's single synchronous borrowed operation
stream for every first-party MVP raster path, including tiled paths; it does
not add a replayable or third GiftUI operation-payload lifetime mode. Canonical
pixel encoding and downstream submission lifetime remain required resolver
inputs because either mismatch can invalidate an otherwise plausible
producer/display pair.
The one-family resolver runs during bounded target initialization, including
on nRF52840, and must justify its incremental RAM, stack, and flash cost with
explicit evidence before this RFC advances.

## Context

The same portable Signal Analyzer presentation must run on macOS Static,
Raspberry Pi/Linux Static, and nRF52840 Static stacks. Those
stacks differ in storage, surface, transfer, input, and presentation mechanics.
A capability system is needed only where those differences affect a semantic
promise or a bound that determines conformance.

[ADR-001](../adrs/adr-001-signal-analyzer-application-boundaries.md) makes the
target host the application composition root and keeps concrete target
identity out of portable Presentation. RFC-002 proposes the framework layer
graph and contract seams. This RFC cannot be folded into RFC-002 because it has
its own accepted Proposal, alternatives, policy model, and future evolution.

The proof of concept's flags and target checks are evidence to classify, not a
catalogue to migrate automatically.

RFC-002's module graph is the governing integration constraint for this RFC.
This RFC does not require a second distribution package and does not move
portable geometry, render operations, frame identities, pixel encoders, or
device types into the capability foundation.

## Requirements

### R1 — Semantic, not target identity

A Capability MUST describe client- or framework-relevant behavior and bounds.
Portable code MUST NOT infer support from platform, backend, board, driver,
controller, transport, or device identity.

### R2 — Catalogue-first inclusion

Every MVP capability family and field MUST cite a concrete Signal Analyzer or
supported-configuration fixture. A fact with no such fixture MUST be removed
from the MVP catalogue or routed to deferred work.

### R3 — Owned contributions

Each selected component MAY contribute typed facts it owns without importing a
higher or concrete integration layer. A component MUST NOT independently claim
end-to-end semantic support outside its responsibility.

### R4 — Deterministic resolution

The same requirements, owned contributions, structural selection, and policy
MUST produce the same effective capability result independent of registration,
discovery, or iteration order.

### R5 — Support, realization, and policy separation

The system MUST distinguish whether behavior is conformingly available, which
software or hardware path realizes it, and which conforming path target policy
selects. Policy MUST NOT manufacture support or weaken required semantics.

### R6 — Preserve relevant constraints

Availability MUST NOT be reduced to a Boolean when dimensions, formats,
capacities, handoff or payload-lifetime form, alignment, or another bound
determines whether a use is valid.

### R7 — Explicit absence

Each requirement MUST state required or optional status and absence behavior.
Missing required MVP behavior MUST invalidate configuration before runtime
start when its facts are knowable during composition or initialization.

### R8 — Immutable declaration, separate health

Effective capability declarations MUST be frozen before the first runtime
cycle. Device loss, backpressure, disconnection, and later failure MUST enter
through operational outcomes rather than silently mutating the declaration.

### R9 — Cross-target equivalence

Static targets MAY use different storage and specialization, but
MUST agree on capability identity, effective results, absence behavior, and
normalized conformance fixtures for equivalent configurations.

### R10 — Bounded static representation

The static capability-system path MUST remain valid when no heap allocator is
available. Contribution construction, initialization-time resolution,
validation-result construction, effective-result storage, and steady-state
access MUST use generated, fixed-capacity, caller-owned, or otherwise
explicitly bounded storage and MUST NOT perform heap allocation. The static
path also MUST NOT require reflection, string lookup, exceptions, unrestricted
existentials, or an unbounded registry.

## Constraints

- MVP capability work is limited by PROPOSAL-004 and `docs/iterations/iteration-001-mvp.md`.
- All three Static configurations must still provide the complete required
  Signal Analyzer semantics; a different implementation alone is not
  necessarily a client-visible Capability.
- Runtime profile, participant bindings and selected implementations are immutable
  for one assembled MVP runtime under RFC-002.
- Capability work must not create upward imports or expose concrete target
  identity to portable views.
- Rich future effects and acceleration are examples for extensibility, not MVP
  catalogue entries.
- `GiftUICapabilities` must not import `GiftUI`, semantic, layout, render,
  execution, failure, runtime, backend, platform, driver, OS/RTOS, HAL, or
  concrete integration modules. Component-side adapters may import their own
  contract plus `GiftUICapabilities` and contribute capability-specific values
  downward.

## Proposed Design

### Fixture-driven workflow

Before defining a family, maintainers record:

1. the portable semantic requirement;
2. at least two relevant configuration fixtures or one negative fixture;
3. the exact component-owned facts that affect conformance;
4. whether the difference is structural selection, semantic capability,
   policy, ordinary configuration, or operational state; and
5. the smallest effective value needed by a consumer.

Only then may a typed family and its resolution rule enter the MVP catalogue.
This prevents the resolver shape from being designed around hypothetical
shadows, alpha, scrolling, or acceleration.

### Three decision planes

```text
build composition
    -> selected implementation families and storage models

bounded initialization
    -> owned facts + semantic requirements + explicit policy
    -> immutable effective capability snapshot or validation failure

runtime
    -> operational health, backpressure, and failure outcomes
```

Facts known only after opening a selected surface or device may be contributed
during one bounded initialization phase. Materially changing the
composition or semantic declaration requires constructing a new runtime.

### Signal Analyzer startup validation boundary

The target host must complete both startup gates before the first runtime
cycle:

1. RFC-002 B2 structural validation proves that the selected runtime profile,
   component implementations, required approved contracts, capacities,
   environmental contracts and product policy form a valid composition.
2. This RFC's resolver proves that the same composition provides
   the one admitted semantic capability, `rasterPresentation`, at the required
   extent and within compatible operation, encoding, submission-lifetime, and
   resource bounds.

These gates are complementary, not a request to mirror every B2 input as a
Capability. A downstream Specification must not expand the MVP catalogue with
separate input, state, component-presence, or other families unless a new
Signal Analyzer or supported-configuration fixture demonstrates a semantic
difference or quantitative constraint under R2. Ordinary required-component
presence and configuration remain B2 validation concerns.

### Typed domain-specific families

Each admitted family defines only the values and combination rule its fixture
requires. A family may compare a level, intersect formats, take a checked
capacity minimum, or validate a composite realization. The MVP does not impose
one universal lattice or one open-ended heterogeneous registry.

Conceptually:

```text
requirement + owned contributions + explicit policy
    -> unavailable with reason
    | available with effective bounds and selected realization
```

Exact Swift generics, tables, IDs, layouts, and diagnostic forms belong in a
Specification after the minimum catalogue is accepted.

### Minimum MVP catalogue: `rasterPresentation`

The minimum catalogue contains exactly one composite family. Its requirement
describes the framework-visible promise needed to present the Signal Analyzer:

- coverage of the required normalized opaque rectangles, positioned text,
  straight-line strokes, clipping, and damage semantics;
- the required logical surface extent;
- conformance to RFC-004's synchronous borrowed one-shot operation-delivery
  contract;
- at least one pixel encoding accepted across raster output and display
  submission; and
- a compatible downstream submission lifetime; and
- bounded raster, payload, and in-flight storage within host policy.

Contributors report only facts they own:

| Contributor boundary | Owned contribution | Not contributed |
| --- | --- | --- |
| Render producer / RFC-004 execution adapter | Required operation-set identity and conformance to the synchronous borrowed one-shot stream contract | Pixel format, device identity, or presentation policy |
| Raster/backend adapter | Operation coverage, ability to consume the common stream contract, producible canonical pixel encodings, produced-buffer lifetime forms, extent limits, and required workspace | End-to-end support or display availability |
| Surface/display adapter | Logical extent, accepted canonical pixel encodings, region/row constraints, buffer borrowing or transfer lifetime, and handoff form | GiftUI semantics or raster selection |
| Target host resource policy | Allowed storage budget, in-flight bound, and preference among otherwise conforming paths | Missing support or weakened semantics |

The resolver validates the common operation-delivery contract and intersects
operation coverage, canonical pixel encoding, extent limits, downstream
submission lifetime, and resource bounds. It returns
either an unavailable result with a stable reason or one effective
`rasterPresentation` value naming capability-level realization properties and
their quantitative bounds. Concrete Swift types such as `RenderOperation`,
`Size`, backend classes, driver enums, and platform handles remain in their
RFC-002 owners; local adapters map them to the closed capability vocabulary.

Canonical pixel encoding and downstream submission lifetime are resolver
inputs as well as properties of the selected realization. Encoding must have a
non-empty producer/consumer intersection. Submission lifetime must prove that
the producer's storage remains valid for the surface or transport's accepted
borrowing, copying, or ownership-transfer contract within the configured
in-flight bound. Neither may be reduced to output-only metadata because either
mismatch defines a required negative configuration fixture.

These realization facts are not client-visible feature flags. The semantic
capability is the complete conforming presentation path. Runtime backpressure
or synchronous handoff refusal remains an RFC-004/RFC-005 outcome; device loss
and downstream failure after accepted handoff remain backend-local operational
health. Neither mutates this result.

Every first-party MVP raster path, including the RGB565 tiled paths, must
consume RFC-004's borrowed operation stream and complete or reserve all
backend-owned derived work before the synchronous offer returns. A backend may
retain only its own derived pixel, tile, transfer, or device data afterward.
It may not retain or replay the GiftUI operation stream. If fixture work shows
that a tiled path cannot satisfy this rule, the affected design must return to
RFC-004/RFC-006 review rather than adding a third payload-lifetime mode inside
a Specification.

### Normalized MVP fixtures and resolution evidence

For the next Host, use the MVP workload on these three targets. Proof-of-concept values
are feasibility evidence; later Specifications own exact declarations and
budgets.

| Fixture | Relevant owned facts | Required effective result |
| --- | --- | --- |
| macOS static | Static producer for the same portable presentation; bounded operation/payload storage; desktop raster and surface path | Complete semantic coverage with allocator-independent capability contribution, resolution, validation, and effective-result access plus all static capacities explicit; runtime profile identity is not exposed as a Capability |
| Raspberry Pi 1/Linux Static + PiScreen | Static producer; RGB565 tiled raster candidate within the supported 480 x 320 bound; 240 x 240 PiScreen fixture; Linux framebuffer accepting 16-, 24-, or 32-bit layouts; default 240 x 16 x 2-byte GiftUI tile | Available bounded tiled realization using the common stream contract; resolver selects compatible encoding/conversion and downstream submission-lifetime inputs shared by renderer and framebuffer rather than probing a concrete display type |
| nRF52840 static + TFT | Static bounded producer; required MVP operations; RGB565 tile raster; 480 x 320 display path; synchronous borrowed SPI submission; maximum 480 x 4 x 2-byte (3,840-byte) tile; no full framebuffer | Available RGB565 tiled realization whose capability contribution, initialization-time resolution, validation result, effective-result storage, and steady-state access require no heap allocator; uses the common stream contract and compatible borrowed submission within the configured storage bound; a full-surface RGBA realization is unavailable |

The nRF geometry in this approved RFC records the original fixture, not a
portable-layout requirement. A 2026-09-27 maintainer-directed replacement with
the physically connected `KMRTM24024-SPI` 240 x 320 TFT was explicitly
approved through coordinated SPEC-001/004/014/015 amendments. The capability
architecture and Raspberry Pi PiScreen fixture remain unchanged; the
replacement fixture requires new implementation and conformance evidence.

At least two effective realizations therefore differ materially: desktop may
use a bounded full surface, while the nRF52840 fixture requires bounded RGB565
tiles and synchronous borrowed submission. The portable presentation remains
unchanged.

Shared resolution is necessary, not merely convenient. The Raspberry Pi and
nRF52840 results depend simultaneously on facts owned by the render producer,
raster/backend, surface/display adapter, and host resource policy. None of
those modules may import all the others or claim end-to-end support under
RFC-002. Direct typed configuration in each host would duplicate the same
intersection and absence rules, make results incomparable, and let concrete
identity checks become the de facto capability model. A negative fixture that
pairs a required operation or extent with incompatible delivery forms, pixel
encodings, or storage bounds must resolve to unavailable independent of
contribution order.

Other observed differences are deliberately not catalogue entries: runtime
profile and selected modules are structural composition; surface dimensions
and rotation alone are ordinary configuration facts used by the family;
backpressure and device health are operational state; hardware acceleration is
a realization detail unless a later semantic requirement depends on it.

For MVP, the logical surface extent and orientation are fixed configuration
facts established before capability resolution and the first cycle. Live
surface resize or rotation while a runtime is active is a non-goal: this RFC
defines no event, invalidation, renegotiation, snapshot replacement, or
component-reassembly lifecycle for it. An extent or orientation change must
not silently mutate the effective capability snapshot. FW-018 preserves the
post-MVP work needed to define and validate such a lifecycle.

### Physical ownership

The candidate architecture places the admitted vocabulary and its pure
domain-specific resolution rules in a small foundational
`GiftUICapabilities` target within the GiftUI distribution package.
Contributors import that contract downward and construct values they own; the
target performs no discovery and imports no `GiftUI` or higher/concrete
integration target. The target host imports all selected components, gathers
their values, supplies policy, and calls the pure resolver.

The ownership and import direction are RFC decisions. Concrete generic
representation, access control, and storage layout remain Specification work.
An arrow means "depends on":

```text
target host -------------------------------> GiftUICapabilities
    |-> runtime/execution contribution ----> GiftUICapabilities
    |-> raster/backend contribution -------> GiftUICapabilities
    \-> surface/display contribution ------> GiftUICapabilities

GiftUICapabilities --X--> GiftUI / execution / backend / integration
```

Effective values flow from the host to selected consumers through host
assembly. `GiftUI` does not re-export the capability target, and portable
Presentation imports only `GiftUI`. This is RFC-002 B12-B13 with no reversed
edge and no new shared boundary.

### Consumption

Portable views receive no general platform or backend query API for MVP.
Framework features consume the smallest semantic effective value at their
own boundary. Target hosts and tooling may inspect stable validation results.
Operational health remains separate from the immutable snapshot.

## Module Responsibilities

| Owner | Responsibility | Must not decide |
| --- | --- | --- |
| `GiftUICapabilities` foundational target | `rasterPresentation` requirement/contribution vocabulary, pure resolution rule, effective result, and stable unavailability reasons | GiftUI/render/execution types, discovery, concrete implementation identity, selected product policy, or runtime health |
| Runtime/render/backend/driver contracts | Contribute only facts they own and consume approved semantic results | End-to-end support outside their boundary or product policy |
| Target host | Assemble requirements, selected components, contributions, capacities, and deterministic policy | Reinterpretation of missing semantics as support |
| Runtime consumers | Read immutable effective values | Contributor identity probing or live mutation |
| Validation tooling | Explain fixtures and normalized results | Resolution or semantic authority |

## Public API Impact

Portable Signal Analyzer declarations remain source-stable and do not gain
target branches. Later Specifications define host assembly, component
contribution SPI, immutable snapshots, validation failures, and any narrowly
reviewed client projection. A global `supports("feature")` registry or Service
locator is not proposed.

## Capabilities Impact

This RFC defines the capability architecture itself. Its first deliverable is
the single fixture-backed `rasterPresentation` family, not a reusable taxonomy.
Structural selection, policy, realization metadata, and operational state
remain distinct even when a target host represents them in one configuration
source.

## Backend Impact

Backends and lower integrations report only their owned render, surface,
presentation, device, or transport facts through local downward adapters. A
backend cannot infer portable UI semantics by itself, probe repeatedly during
a frame, or silently switch to a non-conforming realization. Existing
concrete-type probing between the Linux presenter and tiled renderer is
feasibility evidence to replace with host assembly and normalized resolution,
not an approved dependency pattern.

## Static / Embedded Impact

Static composition may specialize tuples, generated switches, fixed tables, or
direct calls. Correctness cannot depend on optimizer removal of unused code.
The static capability path must remain valid when no heap allocator is
available. Contribution construction, initialization-time resolution,
validation-result construction, effective-result storage, and steady-state
access use generated, fixed-capacity, caller-owned, or otherwise explicitly
bounded storage and perform no heap allocation. The nRF52840 fixture must
demonstrate that behavior, deterministic malformed/duplicate/unsatisfied
handling, and absence of omitted implementation families from the linked
image.

Build-time specialization may reduce the work, but it does not replace bounded
initialization-time resolution because selected surface and device facts may
become known only while the target is initialized. This constraint does not
claim that every unrelated platform or device bootstrap implementation lacks
an allocator; it requires capability-system conformance to remain independent
of one.

## Performance

Resolution occurs during composition or bounded initialization, never in view
evaluation or per-pixel work. Specifications measure resolution time,
hot-path effective-value access, validation construction, and specialization
cost for the actual minimum catalogue. The nRF52840 evidence must separately
report the resolver's bounded initialization work and steady-state snapshot
access; neither may introduce per-frame resolution.

## Memory / Binary Size

Specifications budget the one family requirement, its four contributor
classes and bounded records, resolver workspace, one effective result,
validation result, provenance needed by fixtures, and specialization cost.
Rich names and reports may live in host tooling. Exact field widths and target
budgets remain Specification work. Before this RFC advances, a representative
nRF52840 build or bounded representation fixture must report incremental
linked RAM and flash plus worst-case resolver stack. The result must preserve
the established target limits of at most 192 KiB linked RAM, at most 16 KiB
default display staging, firmware within the 1 MiB device flash with the
896 KiB warning threshold, and zero capability-system heap allocation during
contribution assembly, initialization-time resolution, validation-result
construction, effective-result storage, and steady-state access. If the first
representation is too costly, the first remedy is to reduce record,
provenance, diagnostic, and adapter representation while preserving the same
architecture and normalized result.

## Alternatives

### Build flags only

Compile-time selection is effective for structural impossibility but cannot by
itself represent initialization-time dimensions, formats, quantitative bounds,
or one explainable semantic result.

**Rejected for MVP.** Structural build selection remains useful, but build
flags alone cannot satisfy the required initialization-time validation and
normalized capability result.

### Backend Boolean bag

This is small when the backend owns every relevant behavior, but it loses
cross-component prerequisites, quantitative constraints, and software
realizations outside the backend.

**Rejected for MVP.** No single backend owns the complete presentation path,
and Boolean flags cannot preserve the bounds and cross-component compatibility
needed by `rasterPresentation`.

### String-keyed runtime registry

This is convenient for runtime plugins but introduces allocation, casting,
ordering, identity, and bounded-storage problems unnecessary for the closed
MVP stacks.

**Rejected for MVP.** Its runtime discovery and storage costs conflict with
the closed, bounded static configuration required on nRF52840.

### Encode everything in generic types

This can reject static combinations early but creates large type surfaces for
quantitative and initialization-time facts. Selective specialization plus
typed values is the approved direction.

**Rejected for MVP.** Encoding every fact in generic types cannot represent
all initialization-time values proportionately and would impose excessive type
and specialization surface on the shared architecture.

### Build-time-only resolution

Precomputing every result could minimize device initialization work, but it
cannot validate facts learned only while opening the selected surface or
device. The approved direction permits specialization of build-known facts
while retaining one explicit bounded initialization-time resolver and the same
normalized result across targets.

**Rejected for MVP.** Some required surface and device facts are not available
until bounded initialization, so build-time resolution cannot be the sole
conformance mechanism.

### Replayable tiled payload mode

A separate retained or replayable operation payload could simplify some tiled
implementations, but it would add another lifetime contract, storage shape,
failure matrix, and static cost. The approved direction instead requires all
first-party tiled paths to consume RFC-004's common synchronous borrowed
stream and retain only backend-owned derived data after handoff.

**Rejected for MVP.** No current fixture justifies a second operation-payload
lifetime, and its additional retention and failure obligations would conflict
with the bounded common handoff direction. FW-014 preserves reconsideration
under a future measured requirement.

### Feature-local probing

This delays shared machinery but leaks identity, duplicates policy, and allows
features to interpret the same stack inconsistently.

**Rejected for MVP.** The target fixtures require one comparable result
from facts owned across several components; local probing would duplicate that
resolution and make concrete identity the implicit capability model.

### Mutable capability registry

This models hot plug directly but conflates promised semantics with temporary
health and destabilizes cycle behavior. MVP uses immutable declaration plus
operational outcomes.

**Rejected for MVP.** Runtime health must not silently rewrite the configured
semantic promise; device loss and backpressure remain explicit operational
state under RFC-004 and RFC-005.

## Rejected Approaches

All alternatives above are rejected for the approved MVP direction:

- build flags alone cannot represent initialization-time facts or one
  normalized result;
- a backend Boolean bag loses cross-component ownership and quantitative
  constraints;
- a string-keyed registry does not satisfy bounded static requirements;
- encoding every fact in generic types creates disproportionate type and
  specialization cost while still not owning initialization-time facts;
- build-time-only resolution cannot validate facts learned during target
  initialization;
- replayable tiled payloads add an unevidenced second lifetime and storage
  contract;
- feature-local probing duplicates policy and leaks concrete identity; and
- a mutable capability registry conflates an immutable semantic promise with
  operational health.

These rejections are part of the approved RFC consensus. They do not become
authoritative architecture until their governing ADRs are explicitly
accepted, and they do not authorize implementation before approved
Specifications exist.

## Compatibility

Portable views should not change. Target flags and configuration checks will
be inventoried and classified before migration. No stable capability ABI,
serialized snapshot, plugin protocol, or public generic representation is
proposed for MVP.

## Testing Strategy

- Define one normalized configuration fixture for each MVP target.
- For every startup fixture, test RFC-002 B2 structural validation separately
  from RFC-006 capability resolution, then require both to succeed before the
  first cycle. A missing input or state contract must fail the structural gate
  without creating another MVP capability family.
- Require every `rasterPresentation` field to cite at least one fixture
  assertion, and reject any second family without new accepted fixture need.
- Compare resolution results for equivalent inputs on all three targets.
- Test order independence, missing required behavior, optional absence,
  incompatible constraints, duplicates, malformed values, and workspace
  exhaustion.
- Include negative matrices for operation-set mismatch, no common pixel
  encoding, incompatible downstream submission lifetime, extent overflow, and
  insufficient raster or in-flight storage.
- Assert independently that no common canonical pixel encoding and an
  incompatible downstream submission lifetime each resolve to unavailable;
  neither failure may be hidden as selected-realization metadata.
- Exercise every first-party tiled fixture through the synchronous borrowed
  one-shot operation stream and verify that no backend retains or replays that
  stream after `offer` returns.
- Enforce dependency direction and absence of target checks in portable views.
- Verify omitted implementation families are not linked into static firmware.
- Exercise static capability fixtures with no allocator linked or with
  allocation instrumentation that fails any allocation attempt from
  contribution construction through initialization-time resolution,
  validation-result construction, effective-result storage, and steady-state
  access. Unrelated platform bootstrap allocation is outside this RFC's
  evidence boundary.
- Report incremental resolver/snapshot RAM, worst-case resolver stack, linked
  flash, initialization work, and steady-state access for nRF52840 against the
  established device and firmware budgets.
- Keep host, cross-build, simulator, and connected-hardware claims distinct.

## Risks

- `rasterPresentation` could collapse into ordinary host validation if review
  shows one owner can establish every effective result without duplicated
  cross-component rules; the four contribution matrix and negative fixtures
  must remain review evidence.
- Typed contributions may grow into a generalized Trait framework; FW-008
  preserves that work outside MVP.
- Policy may hide semantic degradation; it may select only conforming paths.
- Generic specialization may increase code size; measure the concrete
  catalogue before choosing representation.
- RFC-004 still owns operation-delivery and handoff semantics, and RFC-005
  owns pre-handoff operational failure plus optional post-handoff diagnostics;
  this RFC only resolves their immutable
  capability-level compatibility facts. Any change to those meanings requires
  coordinated reconciliation before approval.

## Open Questions

No architectural direction remains open among the alternatives previously
listed here. The draft selects:

1. RFC-004's single synchronous borrowed one-shot operation stream for all
   first-party MVP raster paths, including tiled paths, with no third
   GiftUI operation-payload lifetime mode;
2. canonical pixel encoding and downstream submission lifetime as required
   resolver inputs, not output-only realization metadata; and
3. one bounded initialization-time resolver on nRF52840, with representation
   reduction as the first remedy if measured cost is excessive rather than a
   build-time-only or target-local replacement.

SPIKE-001 completed the normalized host-semantic evidence gate: both bounded
RGB565 tiled fixtures consumed the borrowed stream exactly once with no
retained lease, matched their reference images, and stayed within their tile
bounds. The encoding and submission-lifetime negative/control pairs also
returned independent stable reasons for every contributor permutation. This
is feasibility evidence only; it does not establish production types and did
not itself supply the separate target evidence.

SPIKE-002 completed the nRF52840 evidence gate with one reproducible bounded
representation. Relative to its equivalent baseline it added 128 linked RAM
bytes and 1,104 linked flash bytes; its named fixed capability storage was 80
bytes, its conservative worst-case resolver stack bound was 72 bytes, and its
success and worst negative initialization paths each performed 14 counted
operations. Total linked RAM, flash, and 3,840-byte staging remained within
the established limits. Both heaps were disabled, no prohibited allocator
entry point was linked, steady-state access made no resolver invocation, and
omitted implementation families were absent. This is feasibility evidence,
not a production representation or resource budget; the image was inspected
but not executed on target hardware.

The RFC-004 dependency was reconciled before approval.
RFC-004 and this RFC both select synchronous one-shot consumption of the
borrowed GiftUI operation stream, prohibit retaining or replaying that stream
after `offer` returns, treat refusal before acceptance as a frame abort, and
leave only backend-owned derived presentation data and operational health
after accepted handoff. SPIKE-001 supplies shared feasibility evidence for
that meaning.

RFC-004 and RFC-006 are approved with compatible operation-stream and handoff
meanings. Their decisions are extracted into accepted ADRs and are therefore
authoritative architecture.

Family counts, contribution counts, storage layouts, provenance representation,
diagnostic fields, and byte budgets are Specification questions after the
catalogue and resolution need are established.

## Deferred and Follow-up Work

- [FW-069](../future-work/fw-069-capability-inspection.md) defers public capability inspection
  until a consuming tool needs to compare or reproduce effective results.

- [FW-068](../future-work/fw-068-raster-operation-coverage.md) preserves the
  choice between fixed and workload-specific operation coverage if an
  unused operation blocks a viable adapter or exceeds a measured budget.
- [SPIKE-001](../spikes/spike-001-tiled-one-shot-capability-fixtures.md)
  records positive bounded one-shot tiled-path evidence and independent
  pixel-encoding and submission-lifetime compatibility rejection. Its
  disposable host prototype satisfies the normalized semantic gate but does
  not supply nRF52840 resource or zero-heap evidence.
- [SPIKE-002](../spikes/spike-002-nrf52840-capability-path-resource-evidence.md)
  records the completed baseline/candidate nRF52840 comparison, complete-path
  zero-heap proof, and positive RAM, stack, flash, and initialization-work
  evidence for the target gate.
- [FW-006](../future-work/fw-006-generated-target-configuration.md) preserves
  generated target composition and optional derivation of UI workload bounds.
- [FW-007](../future-work/fw-007-cost-aware-capability-planning.md) preserves a
  general measured realization planner and a separate trigger for competing
  uses that defeat independent selection despite a feasible fixed assignment.
- [FW-008](../future-work/fw-008-generalized-component-traits.md) preserves an
  open generalized Trait subsystem.
- [FW-050](../future-work/fw-050-provider-defined-capability-families.md)
  covers supplier-defined families. Revisit when a concrete consumer and
  implementation require a guarantee outside the existing vocabulary.
- [FW-051](../future-work/fw-051-component-reselection.md) defers live
  reselection until a required target scenario cannot fit a fixed assignment.
- [FW-014](../future-work/fw-014-replayable-operation-delivery.md) preserves a
  possible replayable operation contract for a future measured raster need;
  it does not add another MVP payload-lifetime mode.
- [FW-015](../future-work/fw-015-capability-resolver-input-minimization.md)
  preserves later simplification of resolver inputs if ownership or
  measurements prove that compatibility rejection remains enforceable
  elsewhere without target-specific probing.
- [FW-018](../future-work/fw-018-live-surface-reconfiguration.md) preserves
  post-MVP live surface resize and rotation, including the missing lifecycle
  for revalidation, capability snapshot replacement, layout invalidation,
  input remapping, and component reassembly. MVP extent and orientation remain
  fixed before the first cycle.
- Rich rendering capabilities require their own accepted feature need; they
  are not placeholder MVP catalogue entries.

## Decision Summary

The RFC-013 companion amendment above adds a candidate decision for later
extraction/amendment; existing ADRs are unchanged. Its open review points remain
explicit above and in RFC-013, independently of the retained baseline below.

With its fixture evidence complete, this approved RFC is recorded by accepted
ADRs for:

1. separation of structural selection, immutable semantic capability
   declaration, explicit realization policy, and mutable operational state;
2. a fixture-driven typed capability model with explicit constraints and
   absence behavior rather than target checks or Boolean backend bags;
3. target-host resolution through an acyclic bounded foundation compatible
   with Static targets; the MVP fixtures demonstrate that
   the minimum catalogue requires such resolution;
4. one common synchronous borrowed operation stream across first-party MVP
   raster paths, with canonical pixel encoding and downstream submission
   lifetime resolved as compatibility inputs; and
5. allocator-independent bounded initialization-time capability resolution on
   static and constrained targets, subject to explicit incremental RAM, stack,
   flash, initialization-work, and zero-allocation evidence across the complete
   capability-system path.

## References

- [PROPOSAL-004](../proposals/proposal-004-capability-system.md)
- [PROPOSAL-003](../proposals/proposal-003-giftui-mvp-architecture-establishment.md)
- [RFC-002](rfc-002-giftui-mvp-layered-architecture.md)
- [RFC-004](rfc-004-run-cycle-and-frame-transaction.md)
- [RFC-005](rfc-005-failure-diagnostics-propagation.md)
- [ADR-001](../adrs/adr-001-signal-analyzer-application-boundaries.md)
- [FW-018: Live Surface Reconfiguration](../future-work/fw-018-live-surface-reconfiguration.md)
- [GiftUI MVP Scope](../iterations/iteration-001-mvp.md)
- [GiftUI Vision](../VISION.md)
- [GiftUI Principles](../PRINCIPLES.md)
- [GiftUI Framework Proof-of-Concept Specification](../engineering/POC_HISTORICAL_BASELINE.md) — legacy evidence only
- [GiftUI Runtime Profile Migration Plan](../engineering/POC_HISTORICAL_BASELINE.md) — legacy profile feasibility evidence only
- [GiftUI Raspberry Pi Platform](../engineering/POC_HISTORICAL_BASELINE.md) — legacy PiScreen, framebuffer-format, and RGB565 tile evidence only
- [GiftUI Embedded Layer Inventory](../engineering/POC_HISTORICAL_BASELINE.md) — legacy bounded RGB565 and linked-resource evidence only
- [GiftUI nRF52840-DK Platform Specification](../engineering/POC_HISTORICAL_BASELINE.md) — legacy embedded-stack feasibility evidence only
