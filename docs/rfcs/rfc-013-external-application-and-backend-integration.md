---
id: RFC-013
feature: external-application-integration
title: External Application and Backend Integration
status: draft
authors:
  - codex
created: 2026-10-05
updated: 2026-12-30
proposal:
  - PROPOSAL-007
related_rfcs:
  - RFC-001
  - RFC-007
  - RFC-016
  - RFC-003
  - RFC-005
  - RFC-014
  - RFC-002
  - RFC-008
  - RFC-009
  - RFC-011
  - RFC-006
related_adrs:
  - ADR-001
  - ADR-024
  - ADR-027
  - ADR-006
  - ADR-007
  - ADR-008
  - ADR-010
  - ADR-011
  - ADR-012
  - ADR-015
  - ADR-016
  - ADR-025
  - ADR-026
  - ADR-033
  - ADR-017
  - ADR-018
  - ADR-019
  - ADR-020
  - ADR-023
  - ADR-038
related_specs:
  - SPEC-001
  - SPEC-002
  - SPEC-003
  - SPEC-004
  - SPEC-005
  - SPEC-006
  - SPEC-008
  - SPEC-009
  - SPEC-010
  - SPEC-011
  - SPEC-012
  - SPEC-013
  - SPEC-014
  - SPEC-015
related_future_work:
  - FW-006
  - FW-007
  - FW-010
  - FW-013
  - FW-016
  - FW-030
  - FW-035
  - FW-038
  - FW-041
  - FW-022
  - FW-044
  - FW-045
  - FW-047
  - FW-048
  - FW-049
  - FW-050
  - FW-051
  - FW-052
  - FW-053
  - FW-054
  - FW-055
  - FW-056
  - FW-057
  - FW-058
  - FW-059
  - FW-060
  - FW-061
  - FW-062
  - FW-063
  - FW-064
  - FW-065
  - FW-066
  - FW-067
  - FW-068
  - FW-069
related_explorations:
  - EXP-002
  - EXP-003
related_spikes:
  - SPIKE-014
  - SPIKE-068
  - SPIKE-076
supersedes: []
superseded_by: []
target_milestone: ITERATION-004
---

# RFC-013: External Application and Backend Integration

## Summary

The client creates and connects its application components. It presents a
root UI through declarative state, observation and actions. GiftUI owns
the UI infrastructure. [Client composition](#client-composition-and-declarative-ui)
stays outside every GiftUI subsystem, preset and generated integration.

Frontend and Backend are independent logical subsystems. Frontend owns UI
derivation and publication. Backend realizes accepted output. Host coordinates
the session using work signals and outcomes without tracking UI graph state.

The [Static runtime](#static-runtime-scope) serves all three reference Hosts.
The client supplies [Application Requirements](#configuration-and-support-model).
Composition uses a preset or explicit inputs to produce a fully determined
`HostConfiguration` describing the UI infrastructure. A basic preset
[arranges mandatory reservations](#mandatory-reservations-before-activation)
for the declared workload without asking the application to choose an allocator.
[Assembly Validation](#assembly-validation) checks compatibility before the
factory creates a session. Host Core has three coordination responsibilities
— startup, one execution opportunity and teardown. A native runner, existing
firmware and a deterministic test driver can all drive that session.

The product or its runner calls [synchronous `start()`](#startup-authority-and-service)
on the authorized context. Success leaves the session active with initial
UI work pending and no published UI graph. The scheduler grants a separate
opportunity for the first frame just as it does for later frames. This draft
recommends a **direct, synchronous frame offer** from the execution owner
to the selected endpoint. The endpoint knows when output becomes irreversible.
A session-wide terminal failure closes normal admission immediately. The Host
completes teardown through `service()` at the first safe boundary. Genuine
startup failure returns after cleanup. [Q01–Q04](#open-questions) remain
subject to owner review.

Start with the [contract map](#session-contracts), then follow the
[worked example](#one-session-from-first-screen-to-stop) and
[the frame boundary](#direct-frame-offer). The [review index](../reviews/rfc-013/checkpoint-5/README.md)
connects each requirement to a design section and a way to challenge it.

## Context

[Accepted PROPOSAL-007](../proposals/proposal-007-external-application-integration.md) defines three starting points: a virtual display, known hardware with a maintained preset, and product firmware with existing drivers. Signal Analyzer has its own target Host and firmware wiring. A clean consumer package must demonstrate access through documented products.

Review existing runtime, endpoint, session and raster contracts with their owners. RFC-014 owns runtime-derived identity and scoped model access. The Host design starts from participant responsibilities and public integration needs.

### Review baseline and authority — 2026-11-28

The November review used clean `iteration-004-host` commit
`572614e99eecba3e270ec415fa1f4e53d86a7a7e`. The
[28 November acceptance record](../iterations/iteration-003-review/proposal-007-acceptance.md#revision-acceptance--2026-11-28)
explicitly accepts EI-001–008, all ten role reviews and the revised resource
policy. It supersedes the [work plan](../reviews/rfc-013/work-plan.md)'s earlier warning that EI-006–008 and the
ceiling amendment were still proposed. The local pre-RFC Host Composition and
Lifecycle sketch is non-authoritative; the repository Proposal is the later
verified accepted revision. This is post-MVP design assigned to ITERATION-004,
not a change to the closed MVP or automatic amendment of iteration delivery.
During review, HEAD advanced to `fa2c3cb92ad30bcb49b226c71bbe5814c1af27cc`
through the user's separate Principles update. That update is preserved and
reviewed; it adds no RFC/ADR approval. The evidence baseline above remains pinned.

The [discovery working paper](../discovery/giftui-host-architecture-working-paper-v17.md)
is a question and alternative inventory at older baselines, not an owner
contract or demonstration of current behavior. Source observations, predictions,
validation still needed and maintainer choices are separated in the
[review evidence and handoff](../reviews/rfc-013/README.md).

### Draft amendment — 2026-12-21

The previous draft at `4dd6987695e0be1335978f156fa8ccdb587621b0`,
`docs/rfcs/rfc-013-external-application-and-backend-integration.md` (blob
`1e2d9c8de05c8712ddf38d9e1368e59d6fb7479d`), coupled substitution to one
session so that changing a board would preserve application semantics.
It left the point of interposition, evidence of transfer, and a single
resolution with independent endpoint validation insufficiently specified.
The earlier wrapper, fixed pipeline and typed assembly trade-offs remain
in [Alternatives](#alternatives).

The maintainer favoured direct handoff subject to scenario review, supported
revisiting capability validation and agreed with the proposed interpretation
of failed startup. [CP4](../reviews/rfc-013/checkpoint-4/stress-tests.md)
exposed partial output, stale session and queued callback cases. This revision
updates Proposed Design, module and public boundaries, capability validation,
verification and the decision register. It asks SPEC-009/014 owners to reconcile
post-transfer failure, SPEC-015 owners to review construction and cleanup,
and the [four companion RFCs](../reviews/rfc-013/answers-and-companion-amendments.md#companion-scope)
to check their respective boundaries. No approval or delivery change follows.
The [iteration scope](../iterations/iteration-004-backend-and-application-integration.md)
continues to govern I4-AC-001–009, 012 and 013. I4-AC-010/011 were transferred.
EI-006–008 remain accepted design outcomes with separate delivery allocation.

### Independent review amendment — 2026-12-21

[CP6](../reviews/rfc-013/checkpoint-6/README.md) reviewed the CP5 draft
(blob `6175fa4da783f868e1ec2ee4aa2ec2917595297e`).
The direct offer and three coordination responsibilities remain. The first
draft assumed a reusable application could keep identical storage limits,
that a recording target was sufficient to replay input, and that the ordinary
retry path covered the first frame. The limits of the two model schemas,
presentation eligibility rules and active-only opportunities contradict those
assumptions. This revision separates substitution from qualification, identifies
the session owner, and proposes explicit first-offer, control,
failure and test-target rules. The affected decisions remain [Q01–Q04](#owner-decisions-needed-before-approval).
All owner changes below are proposals. Existing ADRs and Specs still govern.

### Lifecycle amendment — 2026-12-22

The [post-CP6 record](../reviews/rfc-013/checkpoint-6/lifecycle.md) supersedes
the first-offer and stop recommendations in CP6 (RFC blob
`886645e86cc1bd7f2453993434aeaf9197eb08cd`). The maintainer chose a separate
ordinary first frame and Host-driven retirement on terminal failure, and
favours control over when startup runs. The December 22 review recommended an
explicit synchronous `start()` over automatic activation by an arbitrary
first scheduler poll. The [December 29 decision](#startup-authority-and-service)
settles that choice. This amendment updates the session contracts,
failure interpretation, public boundary, alternatives, checks and Q01/Q02.
It changes no accepted contract, implementation, iteration gate or approval.

### First UI publication amendment — 2026-12-22

Following the [lifecycle review](../reviews/rfc-013/checkpoint-6/lifecycle.md)
(RFC blob `cb64970b7e7aae7be85977c04348bd4840fec0b6`), the maintainer chose
to defer UI graph construction to ordinary execution. This supersedes the
assumption that bringing up infrastructure also installs all UI observations.
Following the [Frontend assessment](../reviews/rfc-013/checkpoint-6/frontend.md),
the maintainer selected an independent [Frontend subsystem](#frontend-subsystem)
for this design. The subsequent [Q01.2 decision](#initial-state-and-observation)
assigns application subscriptions and pre-publication state to the client.
The exact delivery contract, failure mapping and public interfaces remain
under review. Existing ADRs and Specs still govern.

### Client composition amendment — 2026-12-23

The maintainer removed Application Binding from GiftUI's responsibilities.
The [Q03 review](../reviews/rfc-013/q03/client-composition.md) found that
moving subscription setup into the Host could replace another subscriber
of the Analyzer repository. The earlier design (RFC blob
`cfd6f61746dc8d01649385c7ca2df4497f69c992`) kept those operations together
to guarantee ordered initial facts and partial-start cleanup. Preserve
both guarantees at the boundary between the client and the UI session.
This revises C01/C05–07/C11, composition, activation, shutdown, substitution
checks and Q03. [RFC-002](rfc-002-giftui-mvp-layered-architecture.md) covers
dependency direction and [RFC-016](rfc-016-observable-model-authoring-api.md)
covers authoring. ITERATION-004 does not depend on the later authoring API.
Current ADRs, Specs and iteration gates remain in force.

### Platform execution amendment — 2026-12-23

The maintainer selected [plan plus signal](../reviews/rfc-013/q03/platform-execution.md#6-варианты-контракта)
for Q03. The 28 December working direction revises who combines deadlines.

**Q03 working direction · 28 December 2026.** With [UI timing outside
Host Core](#ui-scheduling-authority), device polling alone does not justify
a common scheduler in the session. Backend and Input ensure progress with
the platform integration. Host coordinates the [effects on the session](#opportunity-and-device-progress).
A preset or runner can offer a combined plan. Verify direct adapter access
on Static before settling the public binding. Existing ADRs, Specifications
and iteration gates still apply.

**Q01/Q03 · 29 December 2026.** The maintainer assigned clock dependencies
and timing requirements to [their consumers](#clock-dependencies). This
revises the session-wide time scale proposed at `b15b55e7`. Once the
scheduler owns UI timing and participants own device progress, Host Core
has no operation that requires reading time. The change affects composition,
startup, failure handling and the [integration checks](#inter-frame-progress-checks).
Analyzer and timed test scenarios keep their own requirements.

### Configuration amendment — 2026-12-26

The [Q05 review](../reviews/rfc-013/q05/README.md) records the maintainer's
choice of infrastructure-only configuration and mixed parameter sizing.
The earlier assembly model at `b74897d7642e640be12dd54970f343f6020bb7cc`
in this file kept preset and custom inputs together to ensure equal checks.
It left unclear what survives an application change. Different workloads can
require different storage even on the same board. Preserve the shared path
and distinguish configuration inputs, concrete infrastructure and evidence
for one application. This affects C01–02, composition, support and testing.
ADR-038 and SPEC-004/013/015 still govern their respective boundaries.
No approval, implementation or iteration commitment changes.

**Q05 follow-up · 26 December 2026.** The first pass left open how to
size resources when implementations differ. The [shared-budget examples](../reviews/rfc-013/q05/README.md#проверка-на-общем-бюджете)
show how a global maximum can exclude a valid path and independent minima
can combine incompatible paths. The maintainer chose to check the supplied
configuration and explain rejection. The sizing rules and checks below
preserve the Q03–04 decision order. [FW-052](../future-work/fw-052-configuration-and-resource-advice.md)
captures developer advice across configurations.

**Q05 descriptor and visibility · 26 December 2026.** The configuration model
at `e5e8759b49d476d19a1a827cb91f4b25b70d5869` in this file distinguishes
fixed and derived parameters to support both product control and automatic
sizing. Two requests can produce equal values today and diverge on upgrade.
The first [Q05 model](../reviews/rfc-013/q05/README.md#дескриптор-и-результат-композиции)
used a separate descriptor for C01, EI-005/006 and C14 to preserve intent
across upgrades. The maintainer chose to keep
participant settings **Opaque** to generic consumers. This preserves the
common checks without requiring a shared schema for every driver. FW-053
and FW-054 defer tool access to individual settings. Validation order,
runtime ownership and approval status are unchanged.

**Q05 configuration identity · 26 December 2026.** At `e5e8759b` the
capability and test sections used configuration identity to connect bounded
device results to off-device evidence. The maintainer chose to keep results
with the profile of the assembly being checked. That context distinguishes
the default and override in EI-006 even when both use the same preset.
EI-008 already records the release separately. C14, diagnostics and support
therefore need no Host configuration ID or label. [FW-055](../future-work/fw-055-configuration-identity-and-correlation.md)
captures correlation across detached reports. Existing binding, resource
and session identities remain in force.

**Q05 minimal composition · 27 December 2026.** The maintainer replaced
the separate descriptor with [typed composition inputs](#composition-inputs-and-effective-configuration).
The [upgrade comparison](../reviews/rfc-013/q05/README.md#проверка-минимального-варианта)
shows that product code can preserve a preset choice, an explicit fixed
limit or a request for derivation even when all three yield the same value.
C01 needs one concrete HostConfiguration. C02 retains the construction
audit. C14 can use build records and manual evidence review. FW-056 and
FW-057 defer reusable tooling. This changes neither the Q03–04 checks nor
the approval or delivery scope.

**Q05 support scope · 27 December 2026.** The three reference Hosts at
`e5e8759b` in this file bounded design validation. The maintainer chose
[Generic Reference Integrations](#support-claims-and-responsibilities)
as GiftUI's own maintenance direction. The [Q05 comparison](../reviews/rfc-013/q05/README.md#generic-reference-integrations)
weighs a ready first screen for R02–03 against the cost of maintaining
an open-ended hardware catalogue. C14 and EI-005/006/008 still require
evidence and owners for each published claim. This choice adds no Host
API, release guarantee or iteration deliverable.

**Q05 minimum commitment · 27 December 2026.** The reference scope left
open who would take a report when a display freezes on touch. The
[Q05 review](../reviews/rfc-013/q05/README.md#минимум-обязательств) records
the maintainer's choice of six conditions for a future support claim under
C14 and EI-005/006/008. The project is moving from proof of concept toward
MVP. Assignments, a public guide and formal service policies would be
premature. FW-058 and FW-059 preserve the follow-up work.

### Q06 trust boundary amendment — 2026-12-27

A synchronous tile interface cannot tell whether a C driver retains its
pointer. The maintainer chose [contract-based trust](#supplier-trust-boundary)
for ordinary composition and targeted verification for adoption. This
clarifies C03, C10, C11 and EI-004/007. [ITERATION-004](../iterations/iteration-004-backend-and-application-integration.md#preparation-before-host-implementation)
requires removal of obsolete infrastructure before Host implementation.
I4-06 will define ownership, lifetime and Static guarantees for the selected
integrations. The [Q06.2 amendment](#static-allocation-boundary) below
sets the scope of the framework guarantee. Integration evidence remains open.

### Preset resource amendment — 2026-12-27

At `1b13bcd5` this RFC allowed preset defaults and product loans under
Q03. Q05 explained how to size one assembly. Neither settled how much of
that work a first-time caller must do. In the [Q06 review](../reviews/rfc-013/q06/README.md)
the maintainer chose preset provision before activation for C02–03 and
EI-003/004. [EXP-003](../explorations/exp-003-runtime-profiles-and-allocation.md#host-integration-experience)
found that a prepared loan could leave a product pool available during a
synchronous run. The experiment covered one owner on macOS. It does not
establish whole-stack allocation behavior or justify replacing a profile.

The [provision rules](#mandatory-reservations-before-activation) and
[substitution checks](#resource-substitution-checks) guide I4-06 review of
SPEC-013 storage, SPEC-014 buffer access and SPEC-015 construction and
cleanup. The resource rules carry forward to the scope below.

### Static runtime scope

**Maintainer amendment · 27 December 2026.** The maintainer approved
one Static configuration per Host in [PROPOSAL-007](../proposals/proposal-007-external-application-integration.md#success-criteria),
I4 and I5. The previous matrix at `7fdf9549` prioritized profile comparison
and reused the existing Pi path. [EXP-003](../explorations/exp-003-runtime-profiles-and-allocation.md)
found no current workload requiring a second execution algorithm. Reducing
the matrix simplifies assembly and validation but requires a Pi port and
independent behavioral checks on each target. No performance gain is assumed.

The application chooses the Host, workload and permitted overrides.
Static is fixed. No runtime selector or heap fallback is required. Target
descriptions can record the runtime for reproducibility. Swift library
linkage and runtime-derived UI structure are independent of this choice.

This changes the draft evidence matrix for EI-001–004, C02–03 and Q07.
The [transition record](../reviews/rfc-013/q06/static-runtime.md)
tracks the source gap and owner reviews, including ADR-006/026 and
SPEC-001/002/013–015. Existing Pi code below illustrates behavior only.
A supported Static route needs separate contract approval and evidence.
[FW-063](../future-work/fw-063-additional-runtime-profile.md) retains the
conditions for reassessment.

### Q07 setup criterion amendment — 2026-12-27

The maintainer [approved option C](../iterations/iteration-003-review/proposal-007-acceptance.md#ei-003-amendment--2026-12-27)
for EI-003 and I4-AC-003. The earlier criterion in this RFC at `163c8e0e`
used steps and files as proxies for setup effort. The prototype lacked a
comparable native macOS path and the Pi path needs a Static port. Even
where a comparison is possible, fewer files can still leave the client
responsible for framework internals. Apply the [direct checks](#client-setup-and-adapter-replacement)
on all three targets. This revises Requirements, Alternatives, Testing
Strategy and Q07. Keep the independent Analyzer conformance checks.

## Scope and Decision Boundary

Review the Host from first screen through component substitution, target validation, release and maintenance. These activities share one architectural dependency: the configured assembly must identify its components, their responsibilities and the configuration for which a claim holds. Lifecycle and ownership are part of that contract. Shutdown during an outstanding transfer exercises one edge case of the porter's contract.

The Host consumes frame semantics from the runtime, scheduling services from the platform, and feature vocabulary and resolution rules from GiftUICapabilities. This RFC defines what the integrator supplies and observes at those boundaries. Resource owners expose the facts they already know. The infrastructure to collect measurements and define budgets belongs to subsequent resource-accountability and optimization work.

## Requirements

These obligations apply to client applications and integrations within the
supported contracts, profiles and validated resource limits. Host and integration
infrastructure must be reusable when the client application changes.
For I4 collect [public access, Analyzer and adapter evidence](#reference-applications-and-driver-evidence).
Confirm reuse across applications by substitution when a second consumer
is available. A successful package build alone cannot establish that claim.
Here, an **external client application** is built in a separately named package
using public products, without privileged package access, copied framework
sources or a dependency on reference-application bootstrap code.

| Proposal outcome | Architectural obligation | Required validation evidence |
| --- | --- | --- |
| EI-001 | Client applications build against public products without privileged package access or copied framework sources. Portable presentation imports only `GiftUI`; platform-specific assembly may import integration products. | Build portable presentation in a separately named clean package on all three Static configurations. Check public imports, dependencies and build inputs. |
| EI-002 | Integration authors can replace the display-output adapter through public contracts while reusing the supported raster and session infrastructure. | Substitute an independently implemented adapter without modifying the application’s portable presentation, Host internals or raster/session implementation. Verify submitted output, failure handling and buffer-reuse timing against the selected adapter contract. |
| EI-003 | An author starts the selected preset with public dependencies, the application's root view, state and documented inputs. An integrator can supply an alternative display through its public contract. GiftUI handles internal assembly, validation and runtime lifecycle. | Follow the [setup checks](#client-setup-and-adapter-replacement) on each Static target. Identify all prerequisites, generated inputs and client obligations. Reject any dependency on copied bootstrap code, framework state machines or handwritten framework storage offsets. |
| EI-004 | Using the Host preserves the behavior defined by existing runtime and rendering contracts: view/model identity, state changes and action dispatch, layout and drawing order, frame cancellation, publication of committed state, transfer of presentation responsibility, typed failure results and resource lifetimes/limits. | Exercise Signal Analyzer on the three Static reference configurations. Check output and actions, failed startup, refused submission, frame abort and shutdown during transfer. Verify release after the last access. |
| EI-005 | Separate guides explain how to build a client application and how to implement an adapter. Each covers setup, supported customization, diagnosis of incompatible configurations, upgrade steps and how to identify the responsible support owner and tested configurations. | An independent developer follows the application guide; an adapter author follows the adapter guide. Record the steps performed, whether each documented result was reproduced, any missing instructions or failed steps, and known limitations. |
| EI-006 | An application can use a vendor’s preset with a separately supplied adapter, change a documented peripheral setting, and run repeatable interaction tests without the target board. After a dependency changes, the integration identifies which capabilities, resource limits and verification results must be checked again. | From a clean client checkout, run the documented preset/adapter combination, apply a supported peripheral override, and replay the same recorded input/time sequence off-board. Update one dependency and rebuild. Compare the selected components, board revision, wiring, variant, effective capabilities and resource limits; rerun affected checks and identify which claims still need device verification. |
| EI-007 | A device adapter can use different compatible transport implementations supplied when the stack is assembled. Changing the transport does not require changes to the device adapter or portable application code. | Submit the same test region through the unchanged adapter using two transport implementations. Check pixel layout, completion reporting and when storage becomes safe to reuse against the adapter contract. Document transport-specific wiring and any language bridge’s copying and allocation behavior, together with the verified configurations. |
| EI-008 | An integration can be handed to another maintainer with enough information and release authority to reproduce its checks, publish an update and support applications using that version. | Give a successor the versioned integration, build/test instructions, compatibility evidence and release authority. The successor reproduces the checks and releases an update; a separately built client application selects that exact version and passes its integration check. Record tested revisions, limitations, upgrade steps and the new support owner. A local package source may be used for this release rehearsal. |

The configured Host exposes three kinds of information to applications and
tools: what the assembled stack can actually support (**effective capabilities**),
which components and settings were selected (**target profile**), and the known
resource reservations, capacities, owners and lifetimes. Costs that a component
cannot report remain explicitly unknown. A reproducible profile identifies the
inputs needed to reconstruct the configuration; it is not proof that every
hardware-dependent claim has been verified.

The containing application may continue running after the UI session ends.
Under the recommended synchronous lifecycle, teardown or failed-start cleanup
returns only when no operation or callback can still access the retired Host
or the caller-loaned buffers and callback contexts used by that session. It
must not return with those resources still awaiting cleanup. Work owned entirely
by an independent platform service may finish later only if its storage and
callback context remain valid independently and it has no remaining path to
retired Host state. Q02 defines the admission conditions for those adapters.

## Constraints

Validate the Static runtime on the macOS Native Application Host, the Linux Display Host on Raspberry Pi 1 ARMv6 and the Zephyr Generic Embedded Host on nRF52840-DK. Keep Static operation finite and zero-heap. Preserve component ownership, typed failures and existing behavioral contracts. A target build needs the actual project toolchain. A support claim needs evidence for its named configuration.

## Proposed Design

### Session contracts

One configured assembly binds several independently owned participants.
Only the session owns the lifecycle phase. Three coordinators use it.
**Startup** consumes validated inputs and produces an active session or a
settled failure. **Execution** admits one serialized opportunity and returns
the next work conditions. **Teardown** closes admission and retires outstanding
accesses. Each has a testable exit condition. Static specializations can share
one stored phase and use scoped calls throughout.

The identifiers below locate the [contract cards](../reviews/rfc-013/checkpoint-3/contracts.md).
They carry no module, allocation or public type requirement.

| Contract | Provider → consumer | Observable guarantee | Review |
| --- | --- | --- | --- |
| C01 | Product and optional preset → composition | Produce a complete HostConfiguration. Keep Application Requirements, the client UI and actual grants separate. No domain factories or client dependency graph. | Q03, Q05 |
| C02 | Assembly Validation → factory → Host Core | Check the configuration against requirements, provision and owner facts. Keep the checked inputs within [one assembly operation](#public-assembly-operation). Return the first ordered failure or verify the actual bindings before delivery. Independent reports grant no access. | Q02–05 |
| C03 | Profile and resource owners → assembly | Use [owner-specific contracts](#resource-provision-and-ownership) to match requirements to actual provision and evidence. Check permitted use, lifetime and last access. | Q03, Q06 |
| C04 | Contributors → Assembly Validation → GiftUICapabilities → consumers | [Resolve the stack once](#capabilities-impact). Evaluate declared UI uses and their permitted combinations against the frozen result. Admit only a variant with matching validated resources and workload. | Q03–04 |
| C05 | Startup → product | Only synchronous `start()` authorizes activation. The product holds [stop intent](#stop-intent-during-startup) until return. Activate once, leaving UI work pending without building a UI graph or starting product acquisition. Retire partial effects including those of a failing call before returning failure. | Q01–02 |
| C06 | Client UI update or input → Execution → platform | Keep admitted facts distinct and ordered under SPEC-009. Report initial and later UI demand through [`.ui`](#scheduler-notification). Coalescing must preserve shutdown. | Q01–03 |
| C07 | Environment → session → runtime and back | Check the external UI grant, binding, phase, reentry, control and eligibility before acknowledging ordinary work. Finalize each admitted portion once. Report the outcome and [pending session work](#opportunity-and-device-progress) to the owner. | Q01–03 |
| C08 | Input → Host and target-gated observations → Execution | Arrange sampling with the platform independently of UI steps. Carry eligibility at observation through submission and seal. Cancel an ambiguous sequence. | Q03 |
| C09 | Execution → endpoint → execution owner | Offer once within the borrow. The [synchronous result](#direct-frame-offer) reports irreversible transfer for that offer. Preserve mutation, publication and transfer as distinct facts. | Q01–02 |
| C10 | Backend → transport, platform and Host | Arrange physical progress with the platform. Report session-relevant readiness, failure and last access. Identify who retains bytes and what permits reuse. | Q02–03, Q06 |
| C11 | Session and suppliers → product | Host retains shutdown and signals `.shutdown` even behind pending UI work. [Platform integration](#shutdown-delivery) provides `service()` independently of frame timing. Completion guarantees no further access to retired state or returned loans. The product keeps its services. | Q02, Q06 |
| C12 | Detecting owner → Host and product | Preserve cause, progress, containment and permitted responses with diagnostics disabled. Close normal admission immediately on session-wide failure. | Q01–02 |
| C13 | External test driver → same session | Inject time, input and completions through supported bindings. Only the [test target](#deterministic-replay-across-bindings) can establish modeled eligibility for its surface. Keep C08 checks and label the evidence. | Q03, Q05 |
| C14 | Configuration owner → release owner | Tie each claim to the actual build, device evidence, limitations and a responsible maintainer. | Q05–06 |

Setup cost, independent guides, release and succession (REQ-02/28/31/32)
are tested outside the session. A runtime method cannot prove those outcomes.

### One session from first screen to stop

Consider an Analyzer embedded in firmware that already owns a shared SPI bus.
The product supplies a borrowed handle, an arbitration binding, one configured
display target, a pointer source and the required text package. The client
wires its own source, repository, use cases and presentation code. It gives
GiftUI a root view expressing state and actions. The client controls when
to observe data and start acquisition, including when UI work is delayed.

1. The assembly checks rights and probe lineage, validates the configuration
   and admits a workload. When firmware is ready to grant access, it calls
   `start()`. Host records provisional registrations before foreign calls
   and returns active with the initial invalidation pending.
2. The scheduler receives `.ui` and grants an ordinary opportunity. Suppose the
   endpoint is busy. The producer body stays uncalled. A client update from the sensor arrives
   before readiness returns. The next permitted opportunity derives the latest
   output. Input waits for evidence of an eligible presented revision.
3. A touch on that revision and an admitted client update arrive before another step.
   A single wake suffices. Preserve both facts and recheck the
   touch at seal and dispatch. A client UI update after seal waits for another
   step. Once a tile transfers, the accepted path owns any later fault.
4. Firmware requests stop during DMA. Alternatively a device fault makes
   the whole session inoperable. In either case the Host closes admission,
   preserves any failure and services retirement once. After the last access
   firmware can reuse its loan and another client can use the bus. Surface
   ownership can pass only once old writes cannot affect the new UI.

Build portable presentation from a clean package without an Analyzer
source or private import. With Analyzer, replace only the display with a
recording target in a fresh assembly. A second lifecycle, different admission
path or privileged import falsifies external substitution.

### Design from the role requirements

The following scenarios explain what each person needs to accomplish and what
the proposed public contracts must make possible. They draw on the discovery
paper's [role requirements and cross-role scenarios](../discovery/giftui-host-architecture-working-paper-v17.md#111-role-driven-design-and-traceability-matrix)
and [application integration scenarios](../discovery/giftui-host-architecture-working-paper-v17.md#182-integration-scenarios-and-coverage).
The R01–R10 identifiers refer to that paper's review questions; EI-001–008 and
the accepted Proposal remain the outcome and scope references.

These are design checks, not claims that the workflows have been implemented.
Use applications whose features and resource needs fit the selected supported
configuration. Component changes happen through documented assembly inputs and
fresh validated sessions where required; no runtime hot-swap is implied.

#### GiftUI Maintainer — R01.1–R01.4

An independent developer wants to add support for a display. The GiftUI
maintainer needs that developer to implement the integration outside Core,
while keeping GiftUI's own support obligations limited to named configurations.
Later, the maintainer changes a Core implementation and needs to check whether
existing integrations still satisfy their public contracts.

**Design check:** build and exercise the external adapter without changing Core
or using package-private access. After the Core change, rerun the relevant
contract and reference-configuration checks. Distinguish compatibility evidence
from a commitment by GiftUI to maintain that third-party integration.

#### Hobbyist / Experimenter — R02.1–R02.4

A developer wants to try a UI before obtaining a target board. They start with
a ready-to-use macOS setup, write the application's views and behavior, and run
it locally. They then build and run the same portable application on a supported
device, using an existing preset or documented integration contracts.

**Design check:** keep portable presentation and behavior code unchanged while
selecting the device Host, display, input and required resources at the application
entry point. Document the target-specific build/setup steps and check feature
and resource compatibility. The developer should not need to copy framework
bootstrap code. A successful macOS run is not proof of device timing or fit.

#### Indie Developer — Known Hardware — R03.1–R03.4

A developer already has a board and display with a maintained preset. They want
to run their application with the preset's defaults, then change a documented
setting such as touch calibration or a supported display configuration without
assembling the framework's internal pipeline themselves.

**Design check:** the preset identifies its board revision, wiring, selected
components and allowed overrides. Apply one override, validate the resulting
configuration and rerun the application's interaction tests on macOS without
the board. Identify which checks still apply and which require a new device
run; a supported override must not silently inherit verification of the defaults.

#### Commercial Application Developer — R04.1–R04.4

A team needs to reproduce a shipped application's integration, diagnose a failed
startup and assess a dependency upgrade. It must know which component versions
and build inputs produced the release, what resources the stack requires, and
who supports each supplied integration.

**Design check:** rebuild from recorded inputs. For an incompatible configuration,
report the failed requirement and limiting component, rather than only a generic
startup error. Show declared capacities and unknown costs separately. Upgrade
one dependency and identify the affected compatibility/resource checks before
claiming the new release is verified; unchanged application behavior alone is
not evidence of unchanged memory use or timing.

#### Hardware Integrator / Platform Porter — R05.1–R05.4

A product already has firmware, an event loop and a working display driver,
possibly written in C. Its developer wants to run a GiftUI session using those
facilities while the firmware retains control of product state, scheduling and
shared hardware. The developer supplies an adapter or language bridge rather
than replacing the product's infrastructure.

**Design check:** connect the driver, input, wake mechanism and supplied storage
through public contracts. Start the UI, process work from the existing scheduler,
and stop it while the rest of the firmware continues. Inject partial-startup
failure and stop during an uncancellable transfer. Verify the Q02 synchronous
retirement rules, valid buffer/callback lifetimes and continued use of borrowed
services. Reject bindings whose completion cannot progress safely during teardown.

#### Display / Component Vendor — R06.1–R06.4

A vendor wants to provide a reusable adapter for its display controller. Customers
use different boards and transport implementations; the vendor should not need
to supply a complete Host or duplicate the controller logic for each customer.

**Design check:** supply two compatible transport implementations to the same
device adapter and submit the same test region. Verify encoding, submission
errors, completion and when storage becomes safe to reuse. Keep board wiring
in the board integration. Publish the demonstrated combinations and limitations;
a controller feature is not available to an application unless the selected
adapter and assembled stack actually expose it. This exercise concerns the
reference raster adapter contract, not a universal pixel interface for future backends.

#### Board / Devkit Vendor — R07.1–R07.4

A board vendor wants customers to run an application using the board's existing
SDK, startup code and drivers. The vendor supplies a preset with known wiring
and peripheral defaults. If it offers both a generic implementation and a
board-optimized variant, customers need to know which one they selected and
which board revisions it has been tested on.

**Design check:** a separately built client application runs with the documented
defaults and supported overrides. Where both variants are offered, select each
without changing portable application code and record its dependencies and
verification results separately. The preset must not initialize or reset
product-owned hardware unless that authority was granted. Revalidate affected
configurations when the vendor updates a driver or board revision.

#### Community Maintainer — R08.1–R08.4

A contributor combines an existing device adapter with board support and shares
the integration as a versioned package. Other applications must be able to use
it without patches to GiftUI Core. Later, another contributor takes over the
package and needs more than the previous maintainer's local build environment.

**Design check:** an independent client builds and runs through the published
instructions and public contracts. Give a successor the dependency pins, checks,
known limitations and actual release authority. The successor reproduces the
checks and publishes an update that a separate client application selects and
verifies. Record the new support owner; changing a maintainer name alone does
not demonstrate a successful handoff. A local release rehearsal is sufficient.

#### QA / Test Infrastructure Author — R09.1–R09.4

A tester wants to reproduce a UI failure without repeatedly operating the board.
They run the application with a controlled clock, scripted input and an adapter
whose completion behavior can be delayed or failed deliberately. They inspect
state and rendered output at named points in the interaction.

**Design check:** repeat the script and compare the same logical observations,
including failure and shutdown behavior. Run the corresponding scenario on the
device and locate the first differing state, output or completion observation.
Preserve input's observed presentation revision when testing delayed events.
A logical replay does not establish physical display timing, DMA correctness or
simulator fidelity; those require separate evidence. Full simulation remains
[FW-022](../future-work/fw-022-contract-accurate-embedded-target-simulator.md).

#### Product / Solution Integrator — R10.1–R10.4

A product team combines a board preset from one supplier, a display adapter from
another and an input driver maintained separately. The display and another
peripheral share a bus managed by the product. The team needs to determine
whether the complete combination works, then reassess it when one supplier's
component changes.

**Design check:** validate the assembled capabilities and resource requirements,
identify who owns each shared resource and how access is arbitrated, and diagnose
incompatible combinations. After the GiftUI session stops or fails to start,
verify that the other client can still use the borrowed service. A released bus
lock alone does not prove that an old display transfer can no longer affect a
new screen. After a dependency update, compare configurations and rerun affected
checks before carrying forward support claims. Full multi-framework presentation
orchestration remains [FW-045](../future-work/fw-045-frontend-neutral-migration-platform.md).

Review these scenarios together: ease of setup for an application author must
not hide an integration author's ownership obligations, and a component vendor's
successful test must not become an unsupported claim about the entire product.
Use the Requirements table to select validation evidence and the Open Questions
register for unresolved contract choices. Preserve the distinction between
predicted outcomes, executed software checks and connected-device observations.

### Client composition and declarative UI

**Q03 maintainer direction.** The product owns the application composition
root. Only client code selects, constructs, connects, observes and retires
its application dependencies. This includes any ViewModel, use case,
repository, domain event adapter, sensor or data source and the associated
business policies. A local view can also use state alone. No application
layering pattern is a prerequisite.

| Boundary | Client supplies or decides | GiftUI responsibility |
| --- | --- | --- |
| UI declaration | Root view, initial values, observable state declarations and client-authored actions | Frontend materializes UI state, preserves structural identity, tracks invalidation and publishes UI revisions. |
| External changes | Own subscriptions, snapshot consistency, source rates, history, application buffering, overflow and any aggregation before UI admission. Retain any required data before UI attachment. | Execution admits bounded work and preserves order. Runtime applies admitted changes in the permitted mutation phase. Only UI observation is attached or retired by Frontend. |
| User action | Define behavior and invoke any use case through client code on the authorized executor. | Validate input provenance, resolve and dispatch the bound action once. No repository lookup or automatic replay. |
| Hardware | Configure application ports such as ADC, select shared services and arbitrate access. | Bind UI devices such as display and touch under their granted rights. Sharing SPI grants no authority over a client's sensor. |
| Session end | Decide whether measurement, subscriptions and domain services continue. Ensure producers cannot access retired UI storage. | Close UI admission, invalidate and drain session-owned routes and borrowed accesses, retire UI state and callbacks, then report completion. |

The authoring direction follows SwiftUI-style state and observation.
`@State` expresses UI state with structural identity. Distinguish an
object whose UI lifetime follows the view from observing a client-supplied
object. `@StateObject` and `@ObservedObject` illustrate these two roles.
`ObservableObject` names the observable model concept. The exact GiftUI
spellings and authoring constraints belong to [RFC-016](rfc-016-observable-model-authoring-api.md#declaration-and-ownership).
These examples establish no new wrapper, protocol or automatic dependency
injection. Frontend can manage a state location or a client-declared
initial value without selecting the model's dependencies. Re-evaluating
a view must never create a domain service, install a repository subscription
or start acquisition.

No GiftUI package, reusable Host, Frontend, Backend, Input, platform binding,
preset or code generator may require or discover a client's object graph.
A generic callback that asks the client to build repositories, a registry
of application services or a generated application composition root inside
GiftUI would still violate this boundary. Code generation may lower declared
UI state and actions and validate their finite requirements. A client
may implement its own composition helper outside GiftUI.

The terms *target host* and *target composition* in the [Analyzer architecture](rfc-001-signal-analyzer-application-architecture.md)
refer here to the application-specific integration at the executable edge.
The proposed split leaves that client responsible for assembling the whole
product. The reusable Host assembles only the UI session. Audit actual
dependencies and operations before migrating any existing target.

#### Application independence

**Q03/Q04 · maintainer decision for the draft, 29 December 2026.**
The [Analyzer review](../reviews/rfc-013/q03/client-composition.md#проверка-независимости-от-analyzer)
found application-specific validation and touch assumptions in the MVP
stack at `b15b55e7`. Extend the composition rule to reusable Host validation,
Backend and Input, including touch adapters. None may require the identity,
measurement rate, queue policy, frame cadence or control layout of Analyzer.

The Analyzer integration qualifies its scheduler, sampling and queue choices
together against [I4-AC-012](#performance). Assembly Validation still checks
the actual UI workload, bindings, capacities and device constraints before
use. A different workload may require another configuration. The same panel
calibration must remain valid when controls move. Check panel coordinates
independently of application hit testing.

Keep the [substitution checks](#client-independence-checks) distinct from
Analyzer qualification. Review SPEC-001/015 before migrating their existing
validation obligations. The [raster startup check](#independent-endpoint-validation)
retains all five operations under SPEC-004/014. The maintainer deferred
the choice of a future minimum to [FW-068](../future-work/fw-068-raster-operation-coverage.md).

### Assemble once at the application boundary

A generic integration supplies defaults for a first screen with a virtual display. A board preset selects the runtime, services, renderer, buffering and presentation, and documents its supported overrides. A custom assembly accepts the same responsibilities from product code. A product can start with a synchronous region writer. Introducing an asynchronous driver preserves view/state intent only when the selected payload ownership and retirement contract is satisfied; the existing borrowed tiled slot cannot escape (Q02).

The composition records board and display revision, component versions, toolchain and flags, runtime, peripheral wiring, variant and buffering. Components contribute capabilities and reservations. Resolve known facts and required probe results before activation; never amend an active effective snapshot (Q04). Expose these facts to client code, tooling and the Test Host. Bind test evidence, limitations and maintainer to the selected configuration. After an override or dependency update, compare the profiles and identify affected checks before extending a support claim.

### Configuration and Support Model

**Q05 maintainer direction · 26–27 December 2026.**
A **GiftUI Target Integration Package** (short **Target Package**, or **Target** in an
unambiguous package discussion) is an optional distribution unit. It can
provide board definitions, bindings to an existing BSP, adapters, presets
and evidence for named combinations. Use the longer name around SwiftPM
targets, display targets and physical devices. The BSP supplies board
services and arbitration under the product's authority. Installing a
package grants no access to a device. A product can assemble a virtual or
physical stack without a Target Package or a preset.

**Description and computation.** A preset describes defaults and permitted
overrides. An integrator can supply equivalent inputs directly. Composition
computes the effective infrastructure configuration from those inputs,
platform constraints and any required workload bounds. The maintainer
selected **A3**. Some parameters are fixed, others are derived. For a
parameter supporting both modes, derivation is the default and an explicit
fixed value is binding. For example, an integrator can fix a storage limit
instead of deriving it from the workload. Preserve that value for checking,
even when it will cause rejection. If a necessary input is missing, the
description is incomplete. Never publish an unresolved automatic setting.

**HostConfiguration** is a distinct, immutable object describing the fully
determined infrastructure. It records the runtime profile, selected stack
components and their connections, platform bindings as configured, policies
and concrete limits. It is the only configuration object required by this
model. Preserve origins needed for construction and reproducibility with
their owners. The object can be inspected
without a live session. It carries no application, device grant, probe
transcript, validation verdict or support commitment. Static composition
can express choices through types and bounded values without a heap object,
runtime registry or second copy of the owners' storage.

**Application Requirements** is a separate description of the UI's required
behavior, permitted alternatives, input needs, resource requirements and
bounded workload. It can inform sizing without becoming part of the resulting
infrastructure object. The client owns the application. [Q04 option C](#ui-requirements-and-conditional-use)
assigns preparation to Frontend with additional guarantees from the
application and suppliers where needed. Composition binds these inputs
before pure validation. Type discovery is optional.

**Validation.** Assembly Validation consumes the complete configuration,
Application Requirements, actual resource provision and owner evidence.
An authorized owner obtains any facts needed for computation before that
computation can finish. Other required observations must be available for
the dependent checks. A fully determined policy can permit several paths.
Only [Capability Resolution](#capabilities-impact) selects the effective
stack behavior at its ordered stage. Parameter computation never invokes
the resolver or evaluates a UI body. Keep per-use choices with the checked
assembly under Q04 option A. Validate each changed assembly afresh, including
a workload change that leaves every infrastructure value equal.

The [current MVP preset](../specs/spec-015-host-configuration.md#terminology)
includes the workload. Its existing contract and exact limits remain in
force. The [Q05 review](../reviews/rfc-013/q05/README.md) compares alternatives
and examines which evidence survives a change.

#### Resource sizing and configuration validation

**Q05 option A.** Check one configuration supplied by the integrator or
derived by the documented composition rules. Evaluate the alternatives
allowed within that configuration. A failure explains why the requested
assembly or variant could not be admitted. It says nothing about whether
a different configuration could work. Host never changes fixed inputs,
redistributes budgets or retries resolution to repair a rejection.

| Point in assembly | Responsibility |
| --- | --- |
| Before composition | Frontend can use static UI structure to identify possible uses and alternatives. Supplement incomplete hints with declared bounds. Keep unknown costs explicit. |
| Composition | Derive independent parameters. For costs that depend on the winning path, fix the available limits in HostConfiguration. Keep each variant's requirements associated with that variant. |
| Before resolution | Owners establish provision, placement, lifetimes and simultaneous demand. Assembly Validation checks mandatory workload and obtains resource evidence for individual alternatives. Preserve the existing profile audit and exact limits. |
| Capability Resolution | GiftUICapabilities evaluates the declared stack candidates once at the capability stage. It computes family-specific requirements such as [raster bytes](../specs/spec-004-capability-contribution-and-resolution.md#byte-bound-and-region-arithmetic) and applies preferences only after compatibility checks. |
| Requirement Evaluation | GiftUICapabilities uses the frozen result and matching workload evidence to select the first jointly eligible UI variant for each use. Composition never repeats either choice. |
| Construction | Bind the selected use within the verified provision. Check the exact endpoint and actual grants. A narrower use of a pool leaves its audited capacity unchanged. |

A resource owner may reserve the maximum for alternatives sharing a
compatible pool when lifetimes exclude overlap and the reservation fits.
Concurrent consumers require a joint peak check. A mandatory constraint
that changes stack eligibility must reach the candidate checks before
ranking. If the owner contracts cannot express it, reject an unverified
combination without a second resolution. A failed alternative leaves the
need in force. Preserve the [existing structural checks](../adrs/adr-031-bounded-canvas-failure-and-startup-gate-integration.md#decision).

Keep the first typed failure and its stage. Make the affected configuration,
limiting owner or requirement, and required versus available amounts
inspectable where known. Distinguish missing evidence from proven shortage.
Detailed explanations can live in tools. Static execution retains bounded
facts and the same failure behavior with diagnostics disabled.

#### Composition inputs and effective configuration

A preset supplies typed settings and permitted overrides. An integrator
can supply equivalent settings directly. Both paths use the same composition
rules and ordered validation. Each owner implements A3 for its own parameters.
Composition combines the results into HostConfiguration before validation.
Neither path requires a HostConfigurationDescriptor, a common parameter
evaluator or a history of every field.

For example, leaving a preset limit unchanged, explicitly requesting
automatic sizing and fixing the limit can all produce 2,560 bytes. Product
code can preserve those choices and reapply them after an upgrade. If a
setting comes from mutable device storage, record the relevant input or
reproducible conditions alongside the build and test evidence.

Trace [direct construction dependencies](#construction-dependencies),
including the origins of derived values that establish those dependencies.
Keep live handles and grants with their owners. A saved profile cannot
establish an actual binding or replace the ordered checks in C02.

**Hybrid ownership · Opaque.** GiftUI defines the roles, connections and
facts needed to check the assembly. Each participant owns its specialized
description, derivation rules and local checks. An integrator can use a
supplier's typed options or replace the participant before composition.
Generic consumers need no way to enumerate or edit private settings.

The effective configuration remains inspectable at the contract boundary.
Owners expose relevant limits, dependencies and guarantees, including
constraints shared with other participants. Preserve attributable failures
and enough provenance to reproduce the inputs, for example a pinned board
definition and override record. A missing required guarantee blocks the
dependent use. Private settings cannot hide a construction dependency or
turn an unknown resource cost into zero.

Measure peak temporary storage and linked cost on Static before choosing
a representation. Static execution needs no settings registry, duplicate
input storage or serialization format.

### Q03 composition decision

The [closing review](../reviews/rfc-013/q03/conclusion.md) settles the
division of responsibilities for this draft. An application author supplies
a portable UI and selects a preset. An integrator can supply the permitted
bindings explicitly. Both routes use the same validation, construction,
activation and retirement contracts. Replacing a participant means building
a fresh verified composition. Neither route grants access to a live session's
internals.

Host Core owns one session lifecycle. Frontend, Backend and Input have
independent responsibilities. This separation does not make every participant
a public extension point. Platform Execution is mandatory infrastructure.
Assembly Validation and the factory establish the composition before startup.
The factory preserves the checked bindings and effective capability result.
Q04 governs how that result is selected and how workloads are evaluated.
Public access, exact constructor dependencies and the separate consumer
demonstration remain open for review.

#### Participant access after assembly

**Q03 · maintainer decision for the draft, 29 December 2026 · option C.**
The factory gives Host Core the verified bindings needed to coordinate
this session. A concrete participant can satisfy its binding directly.
Selection and construction stay in assembly. Host Core owns the session
phase and needs no knowledge of the interfaces used by the external loop.

Each assembly decides whether the integration needs additional operations.
It can create and manage instances exposing just those operations, for
example polling Touch or delivering a display completion. Both sides refer
to the same checked participants and grants. A preset can hide these
instances in its runner. An autonomous device may need none. There is no
required collection of devices, wrapper per participant or separate runtime
object to manage them.

The assembly establishes who keeps each instance alive and who retires its
session access. The product or BSP retains ownership of borrowed devices.
External operations confer no authority to activate a session, admit a UI
step, replace an owner or tear down the stack. Host Core receives the
session effects through the existing participant contracts.

For each mutable state, show how calls exclude conflicting access. Two
interfaces to the same storage alone cannot establish exclusivity. Preserve
required completion paths after ordinary admission closes. Retire registrations
and outstanding accesses before releasing backing, including on partial
failure. An old callback cannot reach a replacement session. See the
[Static checks](#inter-frame-progress-checks) and [Q03 alternatives](../reviews/rfc-013/q03/conclusion.md#доступ-к-участникам-после-сборки).

### Common coordination and raster-specific composition

The recommended boundary coordinates a session through existing semantic
owners; it does not prescribe CPU pixel production as a universal Host stage.
The runtime retains state, actions, layout, frame and publication authority.
The [Frontend subsystem](#frontend-subsystem) groups those
responsibilities for integration while leaving their semantic owners intact.
A presentation subsystem satisfies the one-shot endpoint contract and owns
its realization. For this delivery, that subsystem reuses the existing raster,
surface, session and display target machinery. Pixel layout, region writer,
stride and transport seams belong inside that raster family. This does not
promise a command backend or arbitrary component interchangeability.

The product composition root binds a compatible Frontend and runtime profile,
Backend, a required Platform Execution Binding, applicable input sources
and resource provision. A preset chooses
these on its behalf and publishes permitted overrides. Assembly Validation
checks the selection. Host Core activates, services and retires the resulting
session. A preset grants no implicit device initialization rights. A concrete
Static composition may specialize these responsibilities without registries,
reflection, heap closures or one runtime object per box.

| Participant | Supplies/configures | Starts and replaces | Ownership constraint |
| --- | --- | --- | --- |
| Application/product | Root UI, declared state and actions, workload, resources and session authority | Chooses preset or assembly, authorizes startup, can request orderly stop and rebuilds for replacement | Owns product navigation and lifecycle beyond the session |
| Preset | Infrastructure defaults, sizing rules and permitted overrides | Supplies composition inputs before validation | Carries no implicit initialization authority |
| BSP | Board facts, wiring, peripheral access and arbitration | Initializes only resources for which initialization authority is granted | Borrowing an initialized bus does not permit reset/deinitialization |
| Platform Execution Binding | Wake delivery, safe waiting and access to the authorized context | Product loop, native runner or test driver supplies serialized service opportunities | Required infrastructure even without input. Only Host admits a session step. |
| Input binding | Normalized observations and their provenance | Bind declared sources independently of the execution mechanism | Input routing authority is distinct from execution, bus and display ownership |
| Frontend | Declarative UI, state and actions, layout, semantic publication and ordered frame production | Composition binds the application to the Static runtime before activation | Keeps UI graph state private. Offers frame work directly to the Backend through the runtime. |
| Backend (presentation subsystem) | Existing endpoint plus raster realization and admitted resource/configuration values | Composition chooses before activation | Consumes operations synchronously; only permitted lower-owned derived bytes survive |
| Display adapter/transport | Device protocol, region contract, completion and transport | Adapter vendor supports transport constraints; product injects implementation | Bus lease does not grant presentation authority; stop retires only session accesses |

A display substitution preserves portable source but requires reconciliation
of the new adapter's layout, lifetime, capabilities, resources and evidence.
A transport substitution keeps the same device adapter and source (EI-007),
but rechecks ordering, errors, byte layout and completion. A source-level
foreign bridge must state copy/borrow behavior, callback context, handle
ownership and failure conversion. No stable binary ABI is promised (Q03).

#### Construction dependencies

**Q03 · maintainer decision for the draft, 29 December 2026 · option C.**
Express required inputs and construction order through the concrete
composition. The common Host requires no `HostComponentGraphView`, fixed
role list, dependency masks or general topology validator. Neither the
integrator nor a generator has to supply a parallel description. A typed
factory can require both a transport and storage before building a display
adapter. The assembly must still establish that the chosen transport can
use the shared bus and that the storage is suitable for the transfer.

| Obligation | How the assembly establishes it |
| --- | --- |
| Complete, acyclic construction and permitted dependencies | Use typed inputs and explicit construction order where possible. Review actual factories, including borrowed backing, required callbacks and sources of derived values. Preserve module import rules under ADR-007/008. |
| Compatibility and identity | Assembly Validation checks owner facts and workload. The factory checks actual bindings and grants for both session and external access. Equal types alone cannot identify a device. |
| Safe use and retirement | Check exclusive access, partial cleanup and last use, including callbacks and foreign code. Retain the evidence for each supported integration under I4-06. |

Keep construction, activation and operations distinct. A requester required
by a constructor is a direct dependency. Installing a registration at startup
requires rollback. A sink supplied only for one offer is a call argument.
Review and test these obligations where they arise. No common runtime record
is needed to describe them. See the [Q03 comparison](../reviews/rfc-013/q03/conclusion.md#зависимости-конструирования).

**Migration.** [ADR-038](../adrs/adr-038-construction-graph-and-operational-contracts.md#decision)
and [SPEC-015](../specs/spec-015-host-configuration.md#construction-and-validation)
still require the exact eighteen records, lower-role edges and graph-first
rejection. Their owners must approve the change, including the affected
errors and tests, before implementation. Keep the current checks intact
until then. An empty graph or a successful stub would violate that contract.

### Assembly Validation

**Q03 maintainer decision · 2026-12-23.** Assembly Validation is a distinct
mechanism at the composition boundary, outside Host Core. Presets and custom
assemblies use the same rules. This separation is logical and requires no
additional runtime object, package or lifecycle phase.

1. **Prepare.** Owners supply configuration, requirements and local evidence
   for the selected bindings. An authorized platform owner performs any
   necessary probe separately and cleans up its provisional effects. Missing
   mandatory evidence blocks dependent construction.
2. **Validate.** Assembly Validation compares the supplied facts across
   owners. Preserve the relative order of applicable [SPEC-015 checks](../specs/spec-015-host-configuration.md#construction-and-validation),
   bounded execution, one capability resolution at its designated stage and
   the first failing stage and cause. No driver calls, live construction or
   callbacks occur here. Failure exposes no instance. Success produces an
   immutable report tied to the checked configuration.
3. **Construct and verify.** The factory uses the checked inputs and report.
   The assembly path checks actual owners and endpoint against the validated
   configuration. Preserve the binding to the probed device, storage and
   granted access until use. A matching report alone cannot authorize a
   different device or renew a revoked grant. If the evidence no longer
   applies, retire partial effects and require fresh evidence and validation
   before dependent use.
4. **Activate and service.** Host Core receives the verified composition.
   Startup still requires explicit authority. Host Core enforces session
   identity, phase, admission and retirement as conditions change. It never
   reruns assembly validation or capability resolution in the frame loop.
   A runtime fault follows the owning failure contract.

#### Public assembly operation

**Q03 · maintainer decision for the draft, 29 December 2026 · option A.**
Presets and explicit integrations use one public assembly operation. Given
prepared inputs, it validates, constructs and verifies the actual bindings
before exposing an inactive Host and any [external interfaces](#participant-access-after-assembly).
The product can call `start()` later. Neither platform probes nor activation
become part of pure validation.

The handoff from validation to construction stays inside this operation.
Use the same configuration, requirements, owner evidence and resource
provision throughout. Carry the [checked endpoint projection](#independent-endpoint-validation)
to the factory without a second caller-supplied expectation. Verify both
the Core and external bindings against those inputs. On mismatch, unwind
partial acquisitions after last access and expose neither route. Owners
still check any rights that can expire before use.

**Q04 reporting · 30 December 2026.** The Q03 draft at `5c6736ca` included
an independent Inspect operation for planning. The maintainer deferred it
with [option C](#declared-needs-and-setup-outcomes). Assembly always checks
current inputs and resolves once if it reaches that stage. Neither a saved
result nor a prior check can authorize construction or activation. See the
[Q03 alternatives](../reviews/rfc-013/q03/conclusion.md#единая-операция-сборки).

#### Required facts for startup and resource use

**Q06.3 maintainer direction · 27 December 2026.** A demo, a test and a
shipping application use the same Host validation and startup rules. Each
owner identifies what its selected operations require. Apply the
[supplier contract](#supplier-trust-boundary) and check available facts at
the existing stages. A missing prerequisite blocks the dependent operation.
Establish mandatory reservations before activation and confirm access rights
and the last permitted use before lending a resource.

An unknown property has no effect on startup when no required decision
depends on it. For example, a driver can promise to consume a tile before
return without disclosing its private memory cost. This permits the loan
when the other conditions hold. It leaves total memory use unverified.
Without that lifetime guarantee the synchronous loan cannot proceed.
An optional path may be excluded under the [existing probe rules](#independent-endpoint-validation).

The integrator applies additional product requirements in client composition
or release checks. Keep the existing target acceptance criteria. Separate
startup modes would duplicate the owner checks without resolving a missing
guarantee. No policy selector or catalogue of unknown properties is needed.

### Supplier trust boundary

**Q06.1 working direction · 27 December 2026.** GiftUI relies on a
supplier's explicit contract unless evidence contradicts it. This applies
equally to a first-party adapter and an external implementation. A language
bridge, a borrowed resource and a shared device raise different obligations.

1. The provider implements its published behavior, including the last
   permitted access, callback context and failure behavior where applicable.
   The integrator selects a binding whose promises meet the consumer's needs.
2. Express constraints in types and scoped access where practical. The
   caller respects those constraints across the bridge. A Swift borrow
   cannot prevent arbitrary foreign code from retaining a pointer.
3. Use the existing owner contracts and Assembly Validation for observable
   facts such as capacity, placement and access rights. An absent mandatory
   guarantee blocks the dependent use. A known contradiction invalidates
   reliance on that binding. During execution preserve the owner's failure
   and retirement rules, including outstanding loans.
4. Qualify specific reference paths and strict resource claims using
   [integration evidence](#reference-applications-and-driver-evidence)
   and the applicable [resource checks](#memory--binary-size). A supplier
   declaration alone cannot certify a linked Static image or clear an
   existing safety finding.

For example, the current tiled transport can promise to consume borrowed
pixels before return. If the driver actually queues that pointer for DMA,
the adapter must change or the combination must be rejected. A completed
copy into suitable lower-owned storage remains an option only under the
[applicable handoff contract](#borrowed-streams-are-not-retained-transfer-payloads).
The validator does not execute the driver to discover its behavior.

No trust flag, common evidence provider, registry or mandatory runtime
monitor is added. [Q06 review](../reviews/rfc-013/q06/README.md) distinguishes
declaration, compatibility, observations and qualification.

### Resource provision and ownership

**Q03 maintainer decision · 2026-12-23.** Use specialized resource contracts
for each participant with shared rules for requirements, provision, ownership
and lifetime ([resource option C](../reviews/rfc-013/q03/resource-provision.md)).
The rules apply at each boundary without a mandatory public Resource Provider
or common resource record. A general GiftUI Resource Manager is outside this
iteration. Preserve the [discovery boundary](../discovery/giftui-host-architecture-working-paper-v17.md#2410-scope-deferred-work-and-next-investigation).
A product may use its existing allocator, bus arbiter or platform resource
manager behind a supplied binding. A preset can provide defaults. No common
registry, allocator or new runtime participant is required.

The [Q03 review](../reviews/rfc-013/q03/resource-provision.md) distinguishes
three checks in the existing contracts. The product binds the exact
[UI assets](#replaceable-input-and-application-resource-bindings). Storage
owners supply [capacity and lifetime evidence](#memory--binary-size).
The platform grants specific rights over shared devices. Assembly Validation
checks compatibility. Host Core retires only session effects on failed
startup or stop. Access to an initialized device alone grants no permission
to reset it. The adapter and its integration keep the transfer progressing.
Return a loan only after every consumer has finished accessing it.

**Resource checks at assembly.** Each owner checks internal invariants
and supplies the evidence needed by its consumers. Use existing typed inputs
such as the profile audit, text validation result and endpoint constraints.
[Assembly Validation](#assembly-validation) checks relationships across owners in the existing
[SPEC-015 order](../specs/spec-015-host-configuration.md#construction-and-validation).
For example, the workload must fit the supplied limits, whereas the selected
endpoint projection must match exactly. A larger physical allocation can
back the selected region when its owner permits that use. Private layout
and allocator details stay local unless required to prove a shared constraint.
Keep an owner failure distinguishable from an incompatible combination.
Verify continuity of the actual binding before use as described under
[independent endpoint validation](#independent-endpoint-validation).

#### Mandatory reservations before activation

**Maintainer choice · 27 December 2026.** A basic preset supplies defaults
and arranges the required storage through the responsible participants.
The application supplies workload bounds that composition cannot derive.
An adapter can use a suitable region lent by the product or BSP. A loan
leaves ownership with the lender. Preset storage and loans must satisfy
the same capacity, placement and access requirements for the selected use.

1. **Size and check.** Make the requirements and available capacities
   inspectable by owner before activation. Follow the [Q05 sizing order](#resource-sizing-and-configuration-validation)
   for simultaneous demand, alternative uses and unknown costs. Count each
   physical reservation once. Validation grants no live access.
2. **Construct.** Bind existing regions or acquire the mandatory reserves
   for the selected workload. Verify the actual capacities, placement and
   access rights. On failure preserve the first failing stage, owner and
   cause. Unwind partial acquisitions after last access and leave the
   session inactive. The first ordinary frame runs only after activation.
3. **Run and retire.** Reuse the reserves within their declared limits.
   The owning contract governs exhaustion. Preserve the declared workload. Return each loan after its last consumer finishes,
   including any outstanding device access.

### Static allocation boundary

**Q06.2 maintainer direction · 27 December 2026.** At `197598bb` the
draft left the scope of zero heap open. The maintainer chose to cover
GiftUI's own work. An integrator can reuse an existing driver without
adopting a new allocation contract for its private implementation.

GiftUI uses bounded storage and zero heap through preparation, validation,
construction, activation, operation, failure cleanup, teardown and destruction.
Include implicit allocations, generated GiftUI infrastructure and GiftUI's
own side of adapters, bridges and callbacks in any language. GiftUI cannot
require a heap allocation on its behalf, even before activation. Preserve
[observable semantics](../adrs/adr-006-shared-semantics-runtime-profiles.md#decision).

The application, external adapters, drivers, OS services and other firmware
tasks retain their own allocation policies. GiftUI neither monitors them
nor promises zero heap for the whole stack. A product can lend a suitable
existing region without exposing its allocator. The [supplier boundary](#supplier-trust-boundary)
still applies to access, lifetime and completion. A driver that retains a
synchronous borrow is incompatible regardless of its allocation policy.

For C03/C10/C11 and EI-004/007 distinguish framework behavior from evidence
for the selected integration. I4-AC-007/012 retain their actual build,
allocation, lifetime and target budget checks. An unknown external cost
stays unknown and blocks any stronger claim that depends on it. If that
claim is required for adoption, keep the target blocked for owner review.
[FW-064](../future-work/fw-064-external-allocation-guarantees.md) captures
optional external guarantees and enforcement.

### Frontend subsystem

**Scope clarification · 2026-12-23.** Frontend independence separates
responsibilities inside the current stack. Public contracts for adding
platform-specific UI semantics to this Frontend ([FW-048](../future-work/fw-048-frontend-semantic-extensions.md))
and supplying a replacement Frontend at assembly ([FW-049](../future-work/fw-049-replaceable-frontend.md))
are compatible future directions. Current clients can compose supported
views without either mechanism.

**Maintainer decision for RFC-013 · 2026-12-22.** Frontend is an independent
logical subsystem alongside Backend, as outlined in [discovery §25.1](../discovery/giftui-host-architecture-working-paper-v17.md#251-responsibilities-and-consumers).
It encompasses the declarative UI and UI runtime. The existing semantic,
observation, layout, interaction and runtime owners retain their contracts.
Frontend determines how to derive the first UI, update it and preserve or
discard work on failure. Only Frontend needs to distinguish an absent UI
graph from a published empty screen for those decisions.

The runtime offers frame work directly to the selected Backend.
Backend continues to own endpoint admission, output progress and retirement
of accepted work. Execution preserves sealing, order and one-shot handoff.
Host owns session coordination. A concrete assembly can specialize all these
calls without a public protocol, type erasure or an independently allocated
object for each responsibility.

| Host decision | Information the participant supplies | Internal detail the Host can leave to the owner |
| --- | --- | --- |
| Admit an ordinary opportunity | Pending UI demand, external grant, live binding, session phase and participant eligibility | Whether derivation is initial, incremental or complete |
| Respond to changes in device state | Readiness for pending output, failures, presentation eligibility and evidence of last access | Sampling, timer registration, transfer progress and buffer management |
| Resolve a failure | Exact cause and phase, mandatory effects, scope, permitted dispositions and progress including any transfer | Whether a prior complete root exists and how a candidate was discarded |
| Retire the session | Acquired obligations, finalization and proof of last access | Which UI nodes were materialized and which registrations became live |

Host forwards required revision identities and exact failure context
without inspecting a graph or branching on `hasGraph`. Presence of a graph
cannot prove that input is eligible, that a frame transferred or that any
loan can be released. The target gate and Execution still check presentation
provenance. A test observer may inspect publication independently of Host
control. An adapter exposing only success or failure would lose the required
distinctions. See the [scenario review](../reviews/rfc-013/checkpoint-6/frontend.md).

### Application roles and session lifetime

The current SPEC-015 family still requires all eighteen construction
records and its activation order. In the proposed generalization,
`signalSource`, `signalRepository` and `useCaseSet` are client concerns.
They disappear from the reusable Host contract for **every** application,
including Analyzer. The client retains its own integration checks. Keep
the concrete serialization, bounded admission, UI action and model target,
resource, wake and lifetime guarantees that cross the boundary.

Validate declared UI workload, bindings and capacities independently of
whether the client uses a repository. A settings screen can require pointer
input with no domain source. An analyzer may run acquisition before or
after opening its UI. Both use the same UI assembly procedure. Empty
placeholders and silently skipped validation steps are forbidden. Review
ADR-001/027/038 and SPEC-001/009/010/011/013/015 for the exact migration
and preserve their requirements until separately authorized.

For each integration, identify which participant keeps storage alive
between calls, what callbacks can retain and when the provider can reclaim
it. Include partial startup and pending work at stop. I4-06 must settle
these guarantees for each Static integration before implementation. This proposal
leaves the physical representation and enforcement mechanism open.

### Startup authority and service

**Q02 · maintainer decision for the draft, 29 December 2026.** The product
authorizes and performs activation by calling synchronous `start()` on the
authorized context. A runner can make the same call on its behalf, including
inside `run()`. Validation, construction, scheduler registration and
`service()` grant no authority to activate. Host checks the session phase
and owns the single `activate()` call, subsequent opportunities and retirement.

The [earlier alternatives](../reviews/rfc-013/checkpoint-6/lifecycle.md#запуск-под-контролем-продукта)
at `b15b55e7` left startup authority open. An explicit call lets firmware
choose when to acquire a shared device and account for activation time
before the first UI grant. Unlike shutdown from a callback, startup has a
caller able to choose that moment. No pending start request or scheduler
notification is needed to begin activation.

1. Prepare platform prerequisites under their existing owners. Complete
   slow power-up, reset and any required asynchronous probes outside pure
   validation. For example, return to the BSP event loop if it must deliver
   device readiness. Resolve and validate the prepared assembly once.
   Construction in `.valid` alone grants no permission to activate.
2. Establish the authorized owner, backing and service guarantees before
   admitting facts. Supply each [required clock](#clock-dependencies) before
   its dependent operation. Install notification delivery before the first
   possible signal. Preserve early notifications across the handoff to the loop.
3. On success, `start()` returns active with initial invalidation pending
   and no materialized UI graph. On activation failure it returns the original
   cause after [synchronous cleanup](#failed-start-cleanup-ownership-and-failure-delivery).
   A later `service()` can admit an ordinary runtime step.
   Measure preparation, activation, scheduler delay and first frame separately.
   A separate call provides a scheduling boundary without a latency guarantee.

Starting before the loop does not authorize an executor change. Prove any
handoff preserves affinity, exclusive access, connection identity, any required
timing guarantees and the entire loan scope. Otherwise keep one owner. A scheduler registration cannot
outlive the access it relies on. If no timely owner can take over,
defer activation or provide initial service on the authorized context.

#### Stop intent during startup

**Q02 · option A, maintainer decision for the draft, 29 December 2026.**
Before calling `start()`, the product can decline to start. Any resources
already acquired during preparation remain subject to their owners' cleanup
rules. Once the call begins, the product or runner retains any new intent
to stop outside Host. A callback can record that intent without reentering
the session. Host can finish all authorized activation steps.

- **Success.** After `start()` returns active, the owner can issue
  `requestStop()` before granting the first UI step. The ordinary
  [shutdown path](#scheduler-notification) takes priority over pending
  `.ui`. A serialized `service()` can retire the session with zero frames.
- **Activation failure.** Loss of required access or another activation
  failure still triggers mandatory containment and synchronous
  [failed-start cleanup](#failed-start-cleanup-ownership-and-failure-delivery).
  Preserve the original cause even if the product also wants to stop.
  No active session is returned and no follow-up stop is needed.

This supersedes the [CP6 follow-up](../reviews/rfc-013/checkpoint-6/lifecycle.md#остановка-во-время-запуска)
proposal to check for stop between registrations. The product controls
the first UI grant. Avoiding a first frame therefore requires no Host
cancellation signal, arbitration with publication of `active` or third
startup outcome. [FW-067](../future-work/fw-067-cooperative-startup-cancellation.md)
records when skipping later activation effects could justify that cost.
Duplicate activation and stale runner calls remain invalid. See
[public lifecycle entry](#public-lifecycle-entry) for the rejection boundary.

### Drive and retire a session

**Maintainer direction pending RFC approval.** RFC-013 recommends retaining SPEC-015's synchronous,
idempotent ordered teardown. An adapter may integrate an uncancellable operation
if, before releasing affected Host resources, it establishes that every access
to them has completed. Work may continue after teardown only under independent
platform ownership, with no remaining path into the retired Host. Configurations
requiring asynchronous Host quiescence need a separately approved SPEC-015
amendment (Q02); they are not admitted by the recommended baseline.

| Transition | Recommended owner action | Lifetime, failure and release observation |
| --- | --- | --- |
| Configure / validate | Assembly Validation checks inert inputs in owner order. The factory constructs only on success. | No live construction on validation failure. Retire a mismatched instance before exposing it. |
| Attach / activate | Record provisional effects before foreign calls. Install required infrastructure bindings. Account for any facts actually admitted. | Success leaves initial work pending. Failure contains and retires acquired effects synchronously, preserving the original cause. |
| Active / request work | Signal the authorized context. Keep control and device progress possible while UI work is blocked. | A callback records bounded signals. It cannot recursively enter the session or mutate models. |
| Active / update | Admit one serialized runtime opportunity, including the first frame, only with an external UI grant and eligible work | Preserve admitted facts across coalescing. Distinguish UI demand, pending presentation and required shutdown. |
| Submit | Raster owner obeys selected SPEC-014 lifetime/handoff | Refusal before transfer retains producer ownership; acceptance, backing release and visible presentation are distinct |
| Stop required / quiescing | Close admission, finish mandatory in-flight work and let the Host run ordered teardown through service. Detach UI observation, cancel pointer sequences and pending Host callbacks, retire routing and model registrations. | Keep necessary completion paths alive. Establish the last direct and indirect access to Host backing and loans, including callback contexts. Independent work may survive only with the proof below. |
| Quiescent | Release session owners, reset profile storage only after quiescence, invalidate runtime report | Return establishes no future access to retired Host state or reclaimable caller loans; borrowed product services remain initialized |
| Subsequent start | Construct a fresh complete Host with new valid identities | Reuse of Host backing follows completed teardown; same-instance restart remains excluded |

| Uncancellable operation | Admission requirement under synchronous teardown |
| --- | --- |
| DMA still reads a Host-owned or Host-borrowed buffer | Wait for final access before releasing it. Prove completion can progress while teardown waits in its calling context, including locks, interrupt and executor constraints |
| Independent platform service owns both buffer and callback context from operation start | May complete after teardown returns only if Host callback delivery is synchronously detached and in-progress callbacks can no longer access Host state. Platform backing/context remains valid until its own final access; it cannot be a caller loan reclaimable when Host teardown returns |
| Completion needs the same blocked event loop and still holds Host-owned or Host-borrowed memory | Incompatible with the current contract. Reject this integration shape or propose two-phase shutdown as a separate owner amendment; never timeout-and-free |

For shared SPI, the product/BSP owns arbitration. Teardown releases only session
leases/registrations and does not reset a borrowed bus. Independent platform
ownership proves memory safety, not permission to overwrite another client's
screen: the product must retain presentation authority until old output can no
longer affect the next client. Do not equate a free bus with completed display
handover. A stalled driver has no finite teardown-duration guarantee. Admitted
bindings must establish safe access and completion progress; a cancellation
request or timeout alone cannot prove quiescence.

The owner of each asynchronous completion keeps the necessary evidence in
bounded storage and specifies overflow and failure behavior. A full or
closed UI queue cannot erase the last-access acknowledgement. Runtime keeps
**one SPEC-009 reason set and outstanding bit** with one platform requester
under ADR-038/SPEC-015. A device callback cannot introduce another Runtime
wake authority or enter the session recursively.

### Opportunity and device progress

**Platform Execution Binding (Q03, maintainer direction).** Every session
requires an independently replaceable infrastructure contract for execution.
The product or its runner owns scheduling. The binding connects that owner
to the wake path, including changes to an existing wait.
Host decides which work a call may admit. This division requires neither a
GiftUI scheduler nor a separate object, thread or timer per session. A
manually driven loop must meet the same progress and timing obligations.
The [selected consumers](#clock-dependencies) determine which timing
obligations apply.

**Progress between frames (Q03 working direction).** Each assembly
identifies how required work proceeds with no UI calls, including a static
screen, backpressure and shutdown. An autonomous driver, a platform callback
or a direct poll in an existing loop can supply progress. Neither a thread
per participant nor a universal `ServiceRequirements` interface is required.

| Owner | Work between frames | What crosses the session boundary |
| --- | --- | --- |
| Input, when present | Arrange sampling or event delivery with the platform. | Submit observations through bounded admission with C08 provenance. Polling grants no UI step. |
| Backend | Advance transport, track buffer use and check device readiness. | Report readiness relevant to pending output, presentation eligibility, failures and last access when needed. A timeout alone proves no release. |
| Host Core | Preserve pending UI work and presentation intent. Coordinate admission, failure containment and retirement. | Expose the session outcome, remaining UI demand, pending presentation and urgent control. |
| Platform integration | Bind the chosen progress paths, schedule any required polls, combine deadlines and arm waits. | Make ready work, due checks and pending output visible to the scheduler. A preset can hide the wiring from application code. |

**Optional Service Plan.** An existing firmware loop can poll through
the [access provided by its assembly](#participant-access-after-assembly).
A runner or preset can instead expose one plan for the whole
assembly. Only work requiring the caller's participation needs scheduling
there. Host Core need not track device timers or return an aggregate plan
from `start()` or `service()`. Platform Execution remains required even
without Input. Check [exclusive access on Static](#inter-frame-progress-checks)
for each external route, including callbacks during service.

#### Clock dependencies

**Q01/Q03 · maintainer decision for the draft, 29 December 2026.**
Host Core requires no clock, common time scale or `now()` operation.
Platform Execution still provides wake delivery and serialized access.
An event-driven assembly with no timed consumer needs no clock binding
or placeholder. A scheduler may use a clock privately to enforce an FPS cap.

Each selected implementation owns its timing requirements. A polling Input
adapter might need a sampling interval. A Backend might measure a controller
timeout locally. A different implementation of either role can rely entirely
on events. A consumer can use an internal time source or receive one through
its existing binding. Check required properties such as monotonicity,
resolution or continuity across sleep at the [existing validation boundary](#required-facts-for-startup-and-resource-use).
Missing prerequisites block dependent work. No universal clock interface,
registry or per-component clock allocation follows from this rule.

Independent consumers may share a physical clock or use unrelated counters.
When one participant supplies timestamps or deadlines for another to compare,
the integration establishes compatible units, origin and precision for that
exchange, including any needed conversion. A Backend that signals readiness
can keep its own counter private. See the [scenario review](../reviews/rfc-013/q03/platform-execution.md#часы-и-временные-требования).

The consumer detects loss of usable time or a missed required deadline and
applies its own contract. Report the cause, effects and permitted work through
the ordinary [failure path](#frame-failures-and-containment). Host coordinates
the consequences for session operability. A late check alone proves neither
loss of operability nor last access to a loan. A failed clock cannot authorize
reuse of storage. Preserve the [Analyzer timing obligations](#ui-scheduling-authority)
and mandatory pacing under the existing owner contracts.

#### Scheduler notification

**Q01–03 · option B for notification, 28 December 2026.** The maintainer
selected one Host notification carrying the reason for work and one
serialized service operation. A bare wake leaves the scheduler unable to distinguish a frame
request from a stop that must interrupt the wait. The following names
illustrate the two cases. Swift types and callback representation remain
open.

| Host → scheduler | When to notify | Scheduler → Host |
| --- | --- | --- |
| `onWorkAvailable(.ui)` | Initial invalidation, ordinary UI demand or readiness that makes pending output actionable. | Schedule `service()` under the product's UI policy. The call grants at most one eligible step. |
| `onWorkAvailable(.shutdown)` | An active session requires retirement after a product stop or loss of operability. Close ordinary admission and retain the cause before notifying. | Arrange `service()` at the first safe opportunity, independent of frame pacing, if the current turn has not already completed retirement. |

`onDirty` feeds `.ui` internally. Host owns `.shutdown`. It works even
with a full or closed UI queue and an outstanding Runtime wake. Keep the
single [SPEC-009 requester and reason set](../specs/spec-009-execution-cycle-and-frame-handoff.md#wake-requests-and-pending-presentation)
unchanged. Neither notification acknowledges Runtime work, reports completed
stop or synchronously calls back into the session.

Repeated `.ui` requests may coalesce. A transition to `shutdownRequired`
must still signal `.shutdown` and interrupt any outstanding frame wait.
If both notifications are pending, shutdown wins in either delivery order.
A late UI notification cannot delay retirement or reopen admission. A
shared physical wake is sufficient if it preserves that distinction.

Install delivery before the first possible notification. Preserve the
reason until the owner can reconsider its wait. A signal racing with sleep
must prevent sleep or wake the owner. The platform handles earlier device
checks separately and rechecks applicable deadlines after long work.

C06–07 bind the requester, runtime, scheduler and backing for the lifetime
of one live session. An equal configuration report proves compatibility only.
Reject a different or expired binding before acknowledging either queue, even
if the report, address and local revision numbers have been reused. A scoped
owner can enforce this structurally. An external producer must isolate old
queues or carry valid connection identity from observation onward.

The scheduler makes the same parameterless `service()` call for either
reason. No `allowUI` argument or preliminary Host state read is required.
Host checks binding and non-reentry, then current phase and control before
ordinary eligibility. If shutdown intervenes after a UI call was scheduled,
the next valid call handles retirement at the safe boundary. Otherwise a permitted
active call can enter `runOpportunity` at most once. A notification alone
cannot consume the Runtime wake, seal a batch or force a frame.

| Condition | What the caller learns | Required progress |
| --- | --- | --- |
| Wrong binding, phase or recursive entry | [Explicit rejection](#public-lifecycle-entry) and whether the caller can try again | Leave work unacknowledged. No runtime entry. |
| Active call with no eligible UI work | Remaining UI demand and pending output | Preserve pending work. Wait for the next applicable condition. |
| Granted and eligible | One finalized opportunity with the owning outcome | Seal once. Work arriving after seal belongs to the next portion. Preserve required retry state. |
| Presentation pending | Whether another attempt awaits readiness and any relevant failure | Backend and platform continue independently of UI input. Reconsider outstanding intent on readiness. No frame solely to retire a buffer. |
| Product stop or terminal session fault, including from a callback | Shutdown required until retirement completes, then stopped with any original cause | Service control even in an idle session. No new ordinary work. A nested call cannot report completed stop. |

The pointer prefix is checked at seal. On successful seal, apply state
changes, then completion facts, then semantic actions, preserving order within
each category. Revalidate each action at dispatch. A touch sampled before a
state update can therefore lose eligibility in the same step. Keep a valid
suffix for the next opportunity under SPEC-009.

**Stop through service (Q02, maintainer direction).** The detecting owner
performs mandatory containment under [ADR-015](../adrs/adr-015-layered-failure-disposition.md).
A local failure follows its scoped disposition. If the stack cannot operate,
the Host immediately closes ordinary admission and retains the cause and
`shutdownRequired` until retirement. Serialize that decision with admission.
Finish mandatory mutation, publication, handoff and cycle finalization already
owed. Admit no further ordinary handlers or frames. A product can also request
orderly stop. Both paths converge on one teardown, even when they race.
A terminal fault requires no additional client call to `stop()`.

#### Shutdown delivery

**Q02 · delivery option A, maintainer decision for the draft, 29 December 2026.**
Host signals `onWorkAvailable(.shutdown)` after closing ordinary admission
and recording the cause and `shutdownRequired`. The notification requires
no return value. The platform integration arranges serialized service
independently of frame pacing, successful UI enqueue and the next input.
It preserves the reason across coalescing and the race with sleep. The
backing owner keeps storage and the authorized executor available through
retirement, including during application exit.

If delivery fails or the owner stops servicing the session, Host retains
the cause and shutdown requirement. Admission stays closed. There is no
completion report or permission to reclaim outstanding loans. If no safe
turn is available, completion and the time of resource return cannot be
guaranteed. The next valid turn handles the pending shutdown even if it
was scheduled for UI work. This failure case does not qualify a binding
that loses required notifications.

The [delivery review](../reviews/rfc-013/checkpoint-6/lifecycle.md#доставка-управления-при-остановке)
distinguishes sending a signal from executing service. A successful post
cannot prove eventual execution. Host does not monitor the external loop,
retry notification delivery or require a watchdog or backup wake path.
A failed post never authorizes teardown from an unsafe context.

At the first safe serialized boundary in the current or next `service()`,
the Host runs synchronous, idempotent teardown. Never wait for a callback
to exit from inside that callback. Signal from an interrupt or nested call
and let the owner regain control. Report completed stop with the retained
cause only after [last access](#drive-and-retire-a-session). The [product](#product-response-after-return)
then decides whether the application continues, recovers or builds a fresh
session. A stop request alone cannot certify completion.

#### Public lifecycle entry

**Q02 · maintainer decision for the draft, 29 December 2026.** The
[CP6 follow-up](../reviews/rfc-013/checkpoint-6/lifecycle.md#повторный-вход)
left nested calls open. Reject an invalid public call when the boundary
can do so safely **before** entering the operation. Return the reason to
the caller and project a warning when diagnostics are enabled. The outer
operation keeps its own outcome and obligations. The rejection does not
change session health, acknowledge a wake, seal work, enqueue a retry or
trigger shutdown. Disabled or saturated diagnostics have the same behavior.

| Call on the same live binding | Action |
| --- | --- |
| `start()` during startup or while active | Reject the call without invoking `activate()` again. |
| `service()` during startup, another service turn or teardown | Reject before any owner call. Leave pending UI and shutdown work for the authorized turn. |
| `requestStop()` during startup | Reject the call. The [product retains intent](#stop-intent-during-startup) until startup returns. |
| Stop requested through an authorized signal during active service, including from an action or callback | Accept the request, close ordinary admission and retain shutdown. Finish mandatory work and retire at the first safe serialized boundary. Never run teardown recursively. |
| Stop already pending on that session | Return idempotently. Preserve any fault and the outstanding shutdown. Do not report completion early. |

A nested `service()` cannot consume a valid stop request. A product can
use a signal path without borrowing the live mutable Host a second time.
Prefer excluding illegal calls structurally. A guard inside a Swift
`mutating` method cannot protect an access that already violates exclusivity.
The [Static access checks](#inter-frame-progress-checks) remain necessary.
A stale binding has no authority over a replacement session.

**Owner review.** This public rejection precedes the existing owner
operations. [SPEC-015](../specs/spec-015-host-configuration.md#error-handling)
still maps repeated `activate()` and `.invalidLifecycle` to runtime-scoped
`.safetyNotProven`. [SPEC-009](../specs/spec-009-execution-cycle-and-frame-handoff.md#opportunity-and-sealing)
rejects coordinator reentry with its own active-cycle failure.
Keep mandatory containment whenever the owning invariant has been violated
or safe rejection cannot be proven. Review the distinction under
[RFC-005](rfc-005-failure-diagnostics-propagation.md#bounded-public-execution-and-failure-outcomes)
before adopting it. A warning cannot downgrade either owner result.

#### UI scheduling authority

**Q01 · 28 December 2026.** The product selects its frame rate target or
cap. Its external scheduler enforces that policy and decides when to grant
an ordinary UI step, including the first. A preset can supply the scheduler.
Host Core neither runs a frame timer nor calculates a latest UI start from
the first pending fact. Activation imposes no extra initial interval.

Initial invalidation and admitted UI work request the next eligible step
through the existing wake path. Coalesce notifications and dirty intent
only. Preserve admitted work across device service and apply the sealed
portion in SPEC-009 order, subject to eligibility, cancellation and failure rules.
The next derived frame reflects the resulting state. Several changes can
contribute to one frame. A busy Backend can postpone output while the
latest presentation intent remains pending.

The client sizes its application buffers and decides how to handle bursts
before UI admission. GiftUI bounds its own admission storage and reports
refusal explicitly when full. A missed product timing target alone creates
no Host failure. Device checks, stop, loan retirement and mandatory paced
recovery under ADR-012 and the owning Specifications retain their contracts.

**Compatibility.** This [revision of option B](../reviews/rfc-013/checkpoint-6/lifecycle.md#q01--первое-окно-обслуживания)
separates the scheduler from the target host that currently integrates
Analyzer. [SPEC-001](../specs/spec-001-signal-analyzer-reference-application.md#sink-and-repository-contract)
and [SPEC-015](../specs/spec-015-host-configuration.md#opportunity-and-pacing)
still govern that integration, including acceptance timestamps behind a
coalesced wake, pacing, service latency and queue sizing. Keep I4-AC-012
evidence at that boundary. Moving those obligations out of the common
contract requires explicit owner review before adoption.

### Direct frame offer

C09 proposes that the step owner invoke the selected endpoint synchronously
inside the admitted opportunity. The [existing pipeline](../../Sources/GiftUIRuntimeCore/RuntimeCompletePipeline.swift)
delegates to `owner.offerAndProduce()`. The concrete owner binds the producer
and endpoint. The Host needs the resulting health, work and lifetime facts.
It does not retain the operation stream or finalize the transaction a second
time. This preserves the dependency direction in the
[module map](../architecture/module-dependencies-and-interfaces.md).

| Observable point | Authority | Safe interpretation |
| --- | --- | --- |
| Before the body in an active session | Endpoint | Backpressure preserves intent without consuming refusal budget, including on the first offer. A retryable refusal counts under the owner limit. |
| Production before irreversible transfer | Producer and endpoint | Map the exact failure under SPEC-009. Preserve prior mutation and publication. Reclaim only what is safe to release. |
| Transfer during submission | Backend or display adapter | A prefix can transfer responsibility even on the first failing call. Retain that fact through finalization. |
| Accepted work | Runtime owns logical commitment, Backend owns lower-layer progress | Service health separately. Distinguish the last read of each payload from physical visibility and eligibility for dependent input. |

**Q01.3 · maintainer decision for the draft, 28 December 2026.** The
[27 December direction](../reviews/rfc-013/checkpoint-6/lifecycle.md#q013--необратимая-передача)
preserved irreversible transfer but left the evidence channel open.
The Backend reports whether responsibility transferred irreversibly
**in the synchronous result of this `offer()`**. Execution correlates
that result with the producer outcome from the same call before normalizing
and finalizing the candidate. The call already identifies the offer.
No separate receipt ID, callback or transfer history is required.

For raster output, [SPEC-014](../specs/spec-014-backend-integration.md#types--apis)
already tracks `presentationResponsibilityAccepted` until frame reset.
The Backend captures that fact before reset, including when the first
submission fails after transfer. A queued handoff can transfer responsibility
before any pixels become visible. Host never counts tiles or polls DMA to
infer the outcome. Transfer evidence remains available regardless of which error
Q01.4 reports or whether diagnostics are enabled.

Disposition alone cannot distinguish a valid post-transfer acceptance
from a spurious one when production is incomplete. An immediate callback
would require additional lifetime and reentry rules without a decision
for Execution to make mid-offer. Under the [supplier contract](#supplier-trust-boundary),
Execution checks consistency of the reported facts. Qualification of the
actual adapter establishes whether it reports the physical boundary correctly.

**Recovery deferred · 27 December 2026.** Preserve acceptance and the
exact failure. Apply [Q01.1](#frame-failures-and-containment) containment,
update health and gate affected input. Restoring a partially updated display
or resuming a failed transport needs evidence from the specific stack.
[FW-010](../future-work/fw-010-backend-transport-submission-retry.md)
tracks that work. Host neither initiates repair nor waits for it.
A transfer still in flight raises a separate [lifetime question](#drive-and-retire-a-session).
Keep the payload valid through its last read. A busy DMA channel alone
establishes neither transfer for this offer nor loss of operability.

**Contract reconciliation still required.** The [SPEC-009 endpoint rule](../specs/spec-009-execution-cycle-and-frame-handoff.md#one-shot-frame-endpoint)
preserves acceptance after irreversible output. Its [exhaustive normalization table](../specs/spec-009-execution-cycle-and-frame-handoff.md#error-handling)
classifies an incomplete body paired with acceptance as an unmatched case.
[SPEC-014](../specs/spec-014-backend-integration.md#offer-reservation-and-consumption)
explicitly requires acceptance for every post-transfer body result, with
exact producer error, runtime-scoped `.safetyNotProven` and quiescence if
incomplete. Apply the following distinction in the draft.

| Producer observation | Irreversible transfer reported for this offer | Execution outcome |
| --- | --- | --- |
| Incomplete | No | Apply the ordinary SPEC-009 mapping. A spurious `.accepted` is a contract violation and cannot authorize commit. |
| Incomplete | Yes | Preserve acceptance and the exact producer error. Commit once, enforce runtime safety containment and admit no further ordinary cycle. |
| Complete, valid zero-damage frame | No | Ordinary acceptance is valid. Commit once. |

[SPEC-013](../specs/spec-013-runtime-profiles.md#backend-requirements)
limits the coordinator's endpoint observations to sink capacity and the
returned result. Keep that boundary. Review the SPEC-009 normalization
table and result encoding with SPEC-013/014 and [RFC-005](rfc-005-failure-diagnostics-propagation.md#bounded-public-execution-and-failure-outcomes).
The current [two-byte ceiling for `FrameOfferResult`](../specs/spec-009-execution-cycle-and-frame-handoff.md#performance-requirements)
still applies. Verify the encoding across all three Static targets.
This decision selects no Swift field or layout.

Once acceptance is established, [ADR-010](../adrs/adr-010-synchronous-one-shot-frame-handoff.md#decision)
and [SPEC-009](../specs/spec-009-execution-cycle-and-frame-handoff.md#candidate-frame-and-handoff)
already require one atomic logical frame and Interaction commit under the
reserved revision. An unsafe outcome prevents further normal work. Retire
routing during quiescence after mandatory resolution. Never discard an
accepted candidate or enable input solely because it committed.

A typed endpoint wrapper may observe operations synchronously or mediate a
specific supplier restriction. Its absence, disabled logging or a full trace
buffer cannot alter admission, borrow duration or finalization. Reopen a
mandatory coordinator only if a decision inside transfer needs information
that the endpoint cannot receive in advance or test locally. A check around
the whole call misses surface revocation between tiles. That case needs an
authority held through all writes or arbitration at the irreversible boundary.
See the [scenario comparison](../reviews/rfc-013/checkpoint-4/frame-handoff.md).

### First offer during activation

**Current baseline.** The
[SPEC-015 activation sequence](../specs/spec-015-host-configuration.md#activation)
ties model attachment to the first runtime candidate and gates input on the
first accepted physical presentation. Its error table classifies a failed
initial candidate with no prior root as activation failure. CP6 proposed
unwinding on a busy first offer. The maintainer superseded that proposal.

### First frame after startup

**Q01 · ordinary frame scheduling.** The proposed change requires SPEC-001/009/010/013/015 review.

The selected participants, root declaration or factory, resource limits
and required backing can be ready before any view is evaluated. Successful
`start()` leaves initial semantic work pending. There is no UI candidate,
published semantic revision, pending offer for a published revision or
eligible presentation from this session yet. Absence of a publication is
distinct from a successfully published empty screen.

The first **permitted UI opportunity** uses the normal derivation path with
no previous publication. If shutdown intervenes, `service()` can retire
the session without ever evaluating `body`. No mandatory public `mount()`
or Host lifecycle phase is introduced.

* Bring-up establishes infrastructure and returns active without deriving,
  rendering, reserving, offering or waiting for the first frame. Initial
  invalidation leaves work pending. Host maps `onDirty` to [`.ui`](#scheduler-notification)
  for the scheduler. Only a separate, permitted opportunity starts frame work.
  Neither dirty state nor active status proves endpoint readiness.
* Use the ordinary path from the first opportunity onward. Temporary
  backpressure leaves the session active. Retain the latest **pending
  presentation intent** and track output readiness independently. When
  readiness permits, signal the scheduler to reconsider UI demand.
  Preserve independent device and mandatory recovery requirements.
  Incorporate intervening model changes. Never spin on a blocked intent,
  replay an action, retain a borrowed producer or restart the Host for this.
* There is no new universal retry mechanism or policy. Existing profile
  distinctions between backpressure, counted refusal, production failure
  and terminal loss remain in force. A cold cache changes cost only.
  Acceptance, physical eligibility and buffer retirement require their own
  evidence. Keep presentation-coupled input gated until eligibility is proven.

### Initial state and observation

**Q01.2 maintainer decision · 27 December 2026.** The client owns the
application model independently of the UI session. It can collect data
before startup and after UI shutdown. It chooses when to subscribe, keeps
the initial snapshot consistent with subsequent changes and retains any
required history within its own capacity and overflow policy. Host has no
application subscription hook or special queue for initial data. This
decision concerns client-supplied models. View-local state still follows
[UI identity](#client-composition-and-declarative-ui).

1. The client supplies a consistent snapshot or submits ordinary bounded
   updates. Each change contributes once, either through the snapshot or
   through an update. A domain event alone creates no UI admission. Preserve
   the order, time and outcome of each admitted update.
2. The first permitted UI cycle seals its ordinary batch. Runtime applies
   eligible updates to the client-supplied model in the mutation phase
   before `beginCandidate`. Frontend reads the resulting frozen state.
   Later admissions remain pending for a subsequent cycle, including
   arrivals before observation becomes live. Coalescing wakes must not
   erase admitted work. Callbacks cannot mutate UI state or reenter the cycle.
3. Frontend stages UI observation during derivation and commits it with
   semantic publication. Discarding a candidate removes its staged bindings.
   The application model keeps applied changes. Any permitted later cycle
   reads current state without replaying effects or subscribing again.
   [Q01.1](#frame-failures-and-containment) governs failure and retirement.

**Analyzer contract review.** Under [SPEC-001](../specs/spec-001-signal-analyzer-reference-application.md#sink-and-repository-contract)
and [ADR-027](../adrs/adr-027-bounded-presentation-fact-admission.md#decision),
registration delivers capture and acquisition state immediately. The client
owns both subscriptions and partial registration cleanup. Check that the
adapter has a valid admission destination when installed and that each
accepted fact is applied once. Starting UI or evaluating a view never
starts acquisition. Session retirement must cut access to retired UI
storage even if acquisition continues.

Before adoption, reconcile [SPEC-015 activation](../specs/spec-015-host-configuration.md#activation)
with [SPEC-013 cycle ordering](../specs/spec-013-runtime-profiles.md#run-cycle-coordination)
and [SPEC-010 observation](../specs/spec-010-observable-reference-state.md).
Verify access to the model before a live binding exists, the initial
invalidation and [external UI scheduling](#ui-scheduling-authority). Use the
[Analyzer cases](../reviews/rfc-013/checkpoint-6/lifecycle.md#q012--модель-до-первой-публикации)
to check the boundary without a second mutation path.

### Frame failures and containment

**Q01.1 maintainer decision · 27 December 2026.** The draft at `26bf6c34`
left the first failed derivation open because SPEC-015 places it in
activation. Once the session is active, every frame follows the same
failure rules. A failed derivation is a runtime failure, even before
the first publication. Infrastructure failure during activation still
uses failed-start cleanup.

Each subsystem performs the protective actions its contract requires.
The design adds no obligation to restore a failed subsystem or guarantee
that the stack can resume. Preserve
[ADR-015](../adrs/adr-015-layered-failure-disposition.md#decision) ordering,
the exact cause, scope, effects already applied and any transfer of
responsibility. Host coordinates the session consequences.

- **Noncritical for the session.** The session remains operable. Continue
  permitted work and respect any local restrictions. An isolated facility
  can remain unavailable while other work continues.
- **Critical for the session.** Safe operation of the required stack can
  no longer continue. Close ordinary admission immediately, preserve the
  cause, complete mandatory finalization and follow [Q02 retirement](#drive-and-retire-a-session).

These distinctions describe the effect on the session. They require no
new severity field or general Host retry policy. Existing owner obligations
still apply. For example, SPEC-010 requires exactly one paced retry for a
contained phase violation. Host never branches on frame number or graph
presence. Frontend discards an incomplete candidate and preserves any prior
publication as required. Already applied effects are never replayed.

**Owner review.** Under [SPEC-010](../specs/spec-010-observable-reference-state.md#error-handling)
some binding failures without a prior root prohibit continuation. A pending
dirty wake cannot override that restriction. If the required Frontend can
no longer operate, the session follows the critical path. Reconcile
[SPEC-015](../specs/spec-015-host-configuration.md#error-handling) activation
and residual routing with RFC-005 and F-01a/F-02a before adoption. The
[review record](../reviews/rfc-013/checkpoint-6/lifecycle.md#q011--ошибки-кадра)
separates this decision from the earlier scheduling choice.

### Failed-start cleanup ownership and failure delivery

**Proposed interpretation for Q01/Q02.** [SPEC-015](../specs/spec-015-host-configuration.md#state--lifecycle)
makes `failed` terminal for work. Its teardown and testing obligations still
require cleanup. The inner activation failure hands control to the start
owner. From that point the only allowed internal path is idempotent retirement.
The product receives no live session, retry handle or unretired loan. Never
reactivate the failed instance. A validation rejection occurs before instance
creation and has no instance to retire. A prior external probe still has its
own cleanup obligation.

The synchronous recommendation also applies when activation fails after only
some registrations/acquisitions succeed. A failing foreign registration may
itself have installed or invoked a callback: admit it only if failure guarantees
no surviving effects, or if partial effects are observable and provisional
ownership is recorded before the call so they can be synchronously revoked
and drained. A success-only ledger is insufficient. Cleanup covers direct and transitive
accesses to caller-loaned buffers and callback contexts as well as Host-owned
state; disconnecting a callback does not retire DMA reading a borrowed buffer. The partially constructed Host/start
owner retains the acquisition record and all required backing while it performs
mandatory containment and synchronous cleanup. It returns the original finite
failure to the product only after no pending or in-progress callback can
access released Host state. A driver registration that
cannot be synchronously detached or drained in the calling context is inadmissible
for this path. Independently owned platform work may continue only under the
same no-access-to-Host-or-session-loans proof as normal teardown; borrowed service usability and
presentation authority are checked separately.

Close UI delivery before retiring a binding that may synchronously
publish a final value. A teardown-only notification must not enqueue UI
work or trigger ordinary admission-failure policy. A client may separately
stop its own source or keep it running. Late delivery through a retired
UI route must be impossible even if the client keeps producing data.
Keep independent completion paths alive until loan retirement. Exercise
this ordering during failed activation, product stop and terminal shutdown.

The alternative two-phase extension would need to return the primary failure
**and** a bounded, lifetime-dependent cleanup obligation to the product, retain
partial session/backing until completion, identify who drives progress, and
prevent reuse before release. A dropped handle, timeout or generation check
would not establish retirement. This remains a separate Q02 amendment option,
not the recommended lifecycle and not a quietly added public return type.

### Product response after return

**Q01 · F-03/F-06 · option C, 29 December 2026.** The maintainer selected
product decisions outside the reusable Host for this draft. Assembly
requires no `ResidualFailurePolicy` table or callback. GiftUI never calls
product code to decide how to finalize an operation or protect the session.

Each owner performs mandatory containment. Execution finalizes actual
mutation, publication and handoff once. Host continues only permitted work
while the session remains operable. Loss of operability immediately closes
ordinary admission and triggers [shutdown through service](#drive-and-retire-a-session)
without waiting for a product decision. Where safe return is impossible,
the detecting contract still governs the required protective action.

On safe return the caller learns the outcome and what remains permissible.
It can request an ordinary stop of an active session. Pending shutdown
still requires service and keeps loans live until last access. After
retirement the product can continue without UI or construct a fresh session.
It cannot undo acceptance, replay an action, relax a retry bound or reopen
a failed session. The required outcome remains available with diagnostics off.

The [combined failure case](#failure-case-disposition-for-public-review)
shows why choosing a policy context by priority or intersecting response
sets adds no necessary decision here. A component fault and a runtime
invariant affect different scopes. Both owners must act even when the
first cause alone would have permitted continued runtime work.

**Migration (I4-08).** Preserve [ADR-015](../adrs/adr-015-layered-failure-disposition.md#decision)
ordering. Reconcile its total policy requirement, the [SPEC-003 policy seam](../specs/spec-003-failure-outcomes-and-containment.md#residual-policy-seam)
and [SPEC-015 routing](../specs/spec-015-host-configuration.md#error-handling)
before changing the approved contracts. Map all nine contexts and explicit
no-call cases to mandatory owner effects, session outcomes and external
choices. Verify the [construction graph](../reviews/rfc-013/q03/coverage.md)
and existing pacing, attempt limits and health behavior on all three
Static integrations. The current policy remains in force until approval.

[FW-041 F-01–06](../future-work/fw-041-framework-client-failure-boundary.md#current-architecture-and-contract-review)
covers framework classification and normalization (F-01/02), mandatory
effects and product choices (F-03), client errors and mutation progress
(F-04/05) and public lifecycle policy across the three Static integrations
(F-06).

### Client errors at integration boundaries

**Q01/Q03 · F-04/F-05 · maintainer decision for the draft, 29 December 2026.**
Client code owns its errors wherever it runs, including an action,
subscription or integration adapter invoked during a GiftUI operation.
The client decides whether to record, display or recover from an error.
GiftUI does not accept, classify, store, forward, log or retry client
errors. This also excludes an opaque client error in the Runtime result.
A client can display a message through ordinary UI state.

GiftUI enforces its own contracts. If a client submits an update to a
full GiftUI queue, GiftUI reports the admission refusal to the caller.
It has no knowledge of the reason for the update. A client error alone
cannot invalidate a session or authorize replay of an action.

For work already admitted, preserve actual effects and finalize the UI
operation once. Never publish an incomplete candidate or infer a rollback.
Only the facts needed by the GiftUI operation can cross this boundary.
This decision introduces no client error channel, callback or mandatory
mutation result type. See the [integration cases](../reviews/rfc-013/q03/client-composition.md#ошибки-клиентского-кода).

**Migration gate (I4-08).** The current [SPEC-013 mutation contract](../specs/spec-013-runtime-profiles.md#shared-pipeline-failure-and-mutation-seam)
and [SPEC-015 compatibility rule](../specs/spec-015-host-configuration.md#compatibility)
still require exact configured rejection and execution context through
the owner and policy boundary. Keep that path intact pending approved
amendments. First map each use of the cause to its client owner and each
required GiftUI effect to its operation. Then verify the proposed split
before removing transport. Replacing the cause with a generic framework
fault or silently dropping it in the current pipeline would violate those
contracts.

### Failure-case disposition for public review

The maintainer answers request this F-01–06 map. These are representative
phase-specific cases within the [FW-041 findings](../future-work/fw-041-framework-client-failure-boundary.md),
not a six-case replacement error enum. The table remains open for owner review
(Q01). Public outcomes preserve activation/cycle stage, actual mutation,
publication, accepted handoff, containment and valid next actions. Exact causes
may also be diagnostic; correctness-relevant rejection and execution context
remain authoritative bounded outcomes under the current contracts.

F-04a–d and F-05a–b record the current Analyzer and pipeline contracts.
Their client error transport is subject to the [migration gate](#client-errors-at-integration-boundaries). Observing repositories,
stopping acquisition and rebuilding a failed Analyzer graph are duties of
the client integration in the proposed split. GiftUI still enforces admission
and containment of its own runtime. These rows grant no general Host access
to application components.

F-01a and the no-root branch of F-02a describe the existing SPEC-015 baseline.
In the [Q01.1 direction](#frame-failures-and-containment), both use
ordinary runtime handling after successful activation. The policy rows
below describe the current baseline. [Option C](#product-response-after-return) retains mandatory
effects and moves product choices outside Host. F-06a records the
existing profile limits. Q01 adds no common retry policy. For all rows,
a disposition that disables the session also triggers [Host retirement](#opportunity-and-device-progress).

| Finding / case | Owning contract | Mutation already performed | Publication | Handoff | Permitted next action |
| --- | --- | --- | --- | --- | --- |
| F-01a initial root/candidate failure (current SPEC-015) | Detecting owner, SPEC-013 pipeline, SPEC-015 Activation | Preserve actual progress, no assumed rollback | No prior complete root; discard partial candidate | None for failed initial candidate | Failed activation, synchronous cleanup, return original finite failure; next attempt constructs fresh Host |
| F-01b active candidate failure with owner-permitted containment | SPEC-010/013 owner, SPEC-015 containedCandidateFailure | Applied effects remain applied/dirty as required | Discard candidate; preserve prior complete publication | None for candidate | Allowed continueOperation or quiesceAffectedScope; current preset selects continue. Invariant/identity exhaustion is not automatically containable |
| F-02a semantic/layout/drawing failure before publication | Focused owner/adapter, SPEC-009/013 finalization | Preserve already-dirty state; actual new mutation may add dirty intent | No new publication; release candidate/workspace once | None | Preserve exact failure/context and complete mandatory finalization; no automatic action replay; current SPEC-015 routes absence of a prior root to activation failure. Under Q01.1 apply ordinary runtime rules after activation. |
| F-02b render/offer failure after semantic publication, before acceptance | SPEC-008/009/013 and endpoint | Never undo or replay admitted effects | Published semantic revision remains; routing disposition follows SPEC-009 | Not accepted | Abort candidate, retain prior committed routing, clear failed presentation intent and request no automatic retry for renderProduction/frameOffer failure; route exact failure through layered disposition |
| F-03 mandatory effects versus product policy | ADR-015, SPEC-003/009/015 | Preserve original effects | Determined by originating phase, not caller preference | Preserve actual acceptance | Framework completes containment/health/input/transaction effects first; caller chooses only remaining allowed product actions |
| F-04a ordinary business failure applied through the application boundary | SPEC-001 mutation/application contract | Ordinary acquisitionState.failed(message) or a thrown Start action may mutate failure UI | May publish failure UI through normal derivation; not implicitly unchanged | Later rendering may be offered normally | Client owns business recovery within prescribed mutation/admission; no recursive model mutation from repository callbacks |
| F-04b admission capacity failure during observation start or active delivery | SPEC-001 source/admission mapping, SPEC-009 admission | Rejected ordinary fact not applied; separately attempted reserved failure fact may later apply | No publication from rejected fact; admitted failure fact can later update UI | None from rejected fact | Attempt reserved normalized failure fact; detach both sinks at start, or stop further acquisition after active callback; quiesce affected scope as current policy selects |
| F-04c runtime unavailable, sequence exhaustion or reserved failure slot unavailable | SPEC-001 Error Handling, SPEC-009 admission | Reject without wrap/alias; prior effects not undone | Preserve last complete revision | No new normal offer | Prevent further normal cycles and require fresh runtime/object graph; allowed quiesce/fatal-hook, current target selects quiesce. |
| F-04d capture-revision exhaustion in transition processing or Clear | SPEC-001 Error Handling, repository/source owner | Reject without mutation or wrap; retain failed repository state | Rejected transition publishes no new capture; reserved failure fact is attempted separately and may expose failed state if admitted | No handoff attributable to rejected transition | Stop source delivery, attempt reserved normalized failure fact, detach all observation, quiesce analyzer component and require fresh complete analyzer graph. No residual policy call/fatal-hook choice for this case; failure of reserved delivery routes separately to F-04c |
| F-05a application rejection before mutation | SPEC-013 Shared pipeline failure and mutation seam, SPEC-009/015 | mutationApplied false | No new publication | None | Return exact configured rejection/context; no dirty wake solely for failure; mandatory cleanup and owner policy still apply |
| F-05b application rejection after partial mutation | Same owners | mutationApplied true; effects remain | Stop later fallible stages; candidate unpublished; retain previous publication if present | None | Mark dirty and retain paced rederivation bookkeeping; no rollback/replay; dirty intent cannot override quiescence or safety containment |
| F-06a backpressure / below-limit retryable refusal | SPEC-009 recovery, SPEC-015 residual table | Prior admitted effects remain | Semantic publication not rolled back; candidate routing discarded as prescribed | None | Retain latest intent; allowed paced retry or quiescence, current preset selects pacing. Backpressure does not consume refusal budget; below-limit refusal uses retained count. Third refusal is terminal F-06b; never resubmit original action |
| F-06b terminal refusal / required presentation loss | SPEC-009/015 | Preserve existing semantics | Clear pending intent; retain semantic publication and prior committed routing; abort candidate if allocated | None for refusal; required facility loss may occur before any offer/candidate | Quiesce affected presentation/input; required-facility loss makes no endpoint call. Third retryable refusal/nonretryable refusal is terminal; no success reinterpretation or retry past limit |
| F-06c post-acceptance device fault | SPEC-014 health, SPEC-009 handoff, SPEC-015 backendOperationalFailure | Effects remain | Committed logical state not rolled back | Accepted despite later fault | Complete one-shot drain/health update and prescribed quiescence; no late refusal or duplicate work. Physical completion and buffer retirement remain separate |

**Q01.4 · first detected failure and final disposition, 28 December 2026.**
The [maintainer revised the 27 December decision](../reviews/rfc-013/checkpoint-6/lifecycle.md#q014--совмещённые-ошибки).
The earlier draft returned an ordered collection to help debug a cascade.
R6-03 identified a case where a later failure changes the safe response.
It established no need for a caller to receive a list. The public result
for one offer through finalization now preserves the **first failure
detected**, including origin, phase and original cause. Detection order
does not establish root cause. There is no collection to size, validate
or overflow.

Each owner still performs all mandatory protective actions and preserves
the exact failures its contract requires. Execution finalizes the actual
[handoff](#direct-frame-offer) once. The result separately conveys what
work remains safe after **all** detected failures. A later fault can rule
out continuation without replacing the first cause. Optional diagnostics
may expose later failures. With diagnostics off or saturated, the first
cause, handoff, health, containment and permitted actions remain identical.
A device fault first observed after return belongs to a later health report.

**F-06 · combined faults under [option C](#product-response-after-return).** Suppose a transport fault follows
transfer and the producer then fails to complete. Report the transport
fault first. Preserve the exact producer error at its owner under SPEC-014.
Keep the accepted commit, drain safely, update health and gate input.
The runtime must quiesce even if the earlier fault was locally contained.
Count the affected frame once. Runtime-scoped `safetyNotProven` requires
quiescence. It does not select a product callback. The proposed Host
initiates retirement and reports the actual session state. Review the
transition from SPEC-014/015 with [RFC-005](rfc-005-failure-diagnostics-propagation.md#product-decisions-outside-host).

Inject each failure alone, then both in each permitted detection order.
Check the first cause independently of the final safety outcome, the
owner's producer error, one accepted commit, one failed frame counted
and no product policy call in the proposed Host. Repeat with diagnostics disabled
and with a full diagnostic buffer. Never delay containment to gather errors.

Dirty state can predate an opportunity. If a partially applied/rejected action
leaves the model dirty, a later recovery opportunity with no new mutation may
still fail during layout. It preserves that existing dirty state and permitted
paced rederivation; `mutationApplied == false` does not erase it. The F-05a
mutation-stage rule says no **new** dirty wake solely for that rejection, not
that prior dirty intent is cleared (SPEC-009 finalization; SPEC-013 Error Handling).

Evidence: [SPEC-013](../specs/spec-013-runtime-profiles.md), *Shared pipeline
failure and mutation seam*, *Error Handling* (baseline lines 739–818,
965–1004, 1093–1116); [SPEC-015](../specs/spec-015-host-configuration.md),
*Activation* and *Error Handling* (1288–1311, 1497–1547);
[SPEC-009](../specs/spec-009-execution-cycle-and-frame-handoff.md),
*Behavior* and finalization. Inspection establishes required semantics, not
normalizer equivalence. [RFC-005 companion amendment](rfc-005-failure-diagnostics-propagation.md#rfc-013-companion-amendment--2026-11-28)
owns public failure projection review. No existing carrier or policy table
is changed by this draft.

Inject the same failure on the first and a later frame. With the same
mandatory effects and session operability, expect the same Host action.
Then change the owner's allowed actions by removing a required live
binding. Verify that a dirty wake cannot resume a quiesced runtime.
Distinguish failure before publication, refusal after publication and a
health failure after acceptance. The current
[Pi presentation owner](../../Sources/SignalAnalyzerTargetHost/)
distinguishes these sources while the lifecycle owner
maps an unsuccessful initial presentation to one endpoint invariant error.
This is a migration gap for Q01. Preserve each distinct origin when moving
the first offer to an ordinary opportunity.
Check the entire return path with logging off. A successful cleanup cannot
erase the primary cause or transfer history. Reuse caller storage immediately
and deliver a queued old callback. Even reading a generation number through
the retired pointer fails this test.

### Replaceable input and application resource bindings

Require Input for the sources and actions declared by the UI workload and
profile. A settings screen can need touch without an application data source.
A physical button can require Input without a pointer. A profile omitting
Input altogether would need neither platform observations nor actions
dependent on them. It would still require Platform Execution. This is a
candidate profile change. Current SPEC-015 still requires all eighteen
roles, including normalized input with a pointer binding and the wake requester.

For pointer input the product supplies a replaceable observation adapter,
directly or through a preset. Input normalizes coordinates and contact phases.
On a physical target the local gate associates the observation with the
eligible physical presentation revision at observation time. The
[test-target binding](#deterministic-replay-across-bindings) supplies
modeled evidence only for its own surface. Unknown/stale/unavailable eligibility
is dropped with source-sequence cancellation, never stamped with a newer
revision when a queued event is later dequeued. Execution revalidates provenance
at submission and seal; Interaction resolves against the committed routing
state and the runtime alone dispatches actions (SPEC-009/011).

Replacing the source at a composition boundary must retire its registrations,
cancel old sequences and reject queued old-source phases. The new binding
preserves bounded source identity and sequence/ordinal rules; it cannot reuse
an old active capture. No runtime hot-swap protocol is assumed. The external
adapter check must hold an observation from revision A while B commits, then
prove no B action fires; a valid current observation must still activate its
intended control. This supplements clock/script injection with actual provenance.

For a mixed batch of contacts spanning a change of screen, the latest
revision at dequeue cannot establish provenance for the whole batch. Bind
each observation to the eligible revision on its own connection or cancel the
ambiguous sequence. Repeat after reconnect using identical source, coordinates
and revision numbers. A fresh pair must still dispatch exactly once.

Application asset binding is distinct from buffer reservation. The product
selects the concrete compatible resource package/realization during assembly.
For the current text path, SPEC-005/ADR-023 exact identity joins metrics and
raster data; SPEC-015's ordered resource validation occurs before consumers
activate. The Host retains the selected immutable package until the last layout,
runtime, render, raster and backend consumer retires. A product-owned storage
reader or bus does not weaken that package lifetime or permit replacing bytes
under an unchanged identity.

The recommended public construction path accepts a focused validated binding
through the resource owner's contract, without exposing resource identities in
portable views. Current SPEC-005 resource SPI is package-only and forbids a
standalone resource product; Q03 explicitly includes that access/compatibility
amendment. Same-size mismatched metric/raster packages must fail before
activation. Asset compilation, loading, caches and new resource families remain
outside this RFC; no general resource registry or asset pipeline is introduced.

### Borrowed streams are not retained transfer payloads

A normalized operation, Canvas/resource view or one-shot producer never
escapes its existing synchronous scope. SPEC-014 allows queued or ownership-
transfer handoff only for the zero-or-one-payload full-surface path, retaining
lower-owned bytes. Its tiled path uses synchronous borrow or completed bounded
copy. An asynchronous driver cannot retain the current borrowed tile slot.
A conforming copy into qualified lower-owned storage may be used where the
selected existing contract permits it; changing tiled retirement or retained
caller storage requires the explicit owner amendment in Q02. Logical abort
cannot undo pixels already transferred or release data still read by DMA.

**Pass 1–2 thought experiments (predictions, not executed tests).** A hobbyist
controls only an external package; the maintainer controls exports. Even if
both follow current instructions, package-only constructors prevent live
assembly: declaration compilation alone fails the first-screen criterion.
Q03 therefore requires an actual independently built running client application, not a renamed
in-repository fixture. A product integrator can request stop while a porter controls
an uncancellable driver: freeing on stop request would race its valid pending
transfer and reset the second client's bus. The recommended synchronous contract admits this case only if all Host
access can retire with independent completion progress, or if independently
owned platform state has no remaining Host access. A same-executor dependency
with live Host backing is incompatible; two-phase retirement is a separately
reviewed alternative (Q02).

## Module Responsibilities

These are logical responsibilities. Product boundaries and public type names remain open.

| Module | Responsibility | Dependency impact |
| --- | --- | --- |
| Client application, outside GiftUI | Construct and wire application dependencies, own subscriptions and domain actions | Depends on public UI contracts. Reusable modules have no reverse dependency. |
| Frontend (GiftUI and UI runtime) | Portable declarations, state, actions, layout, publication and frame production | Portable views depend only on GiftUI. Host consumes work and outcomes without inspecting UI storage. |
| Host composition and factory | Composition computes HostConfiguration. The factory constructs from validated inputs and checks the actual bindings. | Own the handoff to Host Core and discard mismatched instances. |
| Assembly Validation | Check compatibility across owners and return the ordered result | Depends on owner contracts and supplied evidence. Can run without an active session. |
| Host Core | Start, service and retire the verified session | No board preset dependency or repeated assembly checks. |
| Platform Execution Binding | Connect wake delivery and serialized service to the external scheduler, which controls UI timing | Required independently of Input. A preset can supply it. [Clock requirements](#clock-dependencies) belong to consumers. |
| BSP and other platform services | Wiring, device services and arbitration | Existing firmware may supply services and retain hardware authority. |
| Input | Normalize observations and preserve source identity, order and observation-time evidence | Replace the source independently of the display transport. Retire its registrations and cancel old sequences. |
| Target-local gate | Attest which revision is eligible at observation time | Tied to the target. Recording bytes alone confers no eligibility. |
| Execution and Interaction within Frontend | Check admission and seal, enforce cancellation and resolve against committed routing | Only the runtime dispatches actions. It has no board dependency. |
| Backend | Accept or decline the direct frame offer through the endpoint and report progress, failure and last access | Coordinates the renderer, surface and transport below. Acceptance, physical eligibility and storage release are distinct. |
| Product diagnostics and tools | Explain bounded outcomes and compare configuration evidence | Removing the observer preserves mandatory failure handling and the next legal actions. |
| Renderer, surface and buffering | Produce agreed pixels and identify storage owner, limits and reuse rules | Consume render operations and presentation constraints. |
| Presentation adapter and transport | Submit regions and report failure, completion and release | The adapter takes its transport from composition and remains reusable across boards. |
| GiftUICapabilities | Own Capability Resolution and Requirement Evaluation | Assembly Validation invokes resolution. Host Core and tools consume results without duplicating decision rules. |
| Presets and Test Host | Supply production defaults or deterministic substitutes | Assemble lower-level modules through the public integration path. |

## Support Claims and Responsibilities

**Generic Reference Integrations · Q05 direction B.** GiftUI intends to
maintain the framework and a small set of reusable integrations. Hobbyists
can try a screen locally and indie developers can start on known hardware.
The same paths can help evaluate GiftUI before migrating a product.

| Integration | Current design and validation target |
| --- | --- |
| macOS Native Application Host | Native application lifecycle with Static Runtime |
| Linux Display Host with framebuffer | Raspberry Pi 1 ARMv6, Static Runtime |
| Zephyr Generic Embedded Host with an SPI display | nRF52840-DK, Embedded Static Runtime |

Generic describes reuse across applications. A release claim covers only
the documented combinations and verified overrides it explicitly includes.
For example, the Linux integration does not establish support for every
framebuffer device. Vendors and community maintainers can undertake support
for their own integrations independently. A passing test or use of a GiftUI
component creates no maintenance obligation for the whole stack.

The release owner names the reproducible configuration covered by a claim
in the release documentation and identifies its workload separately.
GiftUI defines no configuration ID or label, even as an optional input.
For a preset record its revision and actual overrides. For a custom assembly
cite the product's assembly source revision and build inputs. In both cases
keep the target profile with the checks, limitations and responsible owners.
Record unit and session observations separately where relevant.

**Q06.4 maintainer decision · 27 December 2026.** Apply the
[Q05 evidence rule](../reviews/rfc-013/q05/README.md#применимость-доказательств).
Each new assembly undergoes [validation](#assembly-validation) against
its current inputs. Host needs no configuration history. The configuration
owner reviews the assumptions behind earlier test results outside Host.
Carry forward only evidence that still applies and rerun affected checks
before extending the claim. If a dependency is uncertain, repeat the check
or leave that claim unverified. No automated dependency analysis is required.

**Minimum commitment for a future support claim.** The configuration owner
accepts responsibility for the integration within the stated scope. The
release owner authorizes publication and communicates changes to that scope.
One person can do both. A claim entails six commitments.

1. Keep the covered configuration reproducible.
2. Document known limitations.
3. Accept reports of integration failures without requiring users to
   identify the faulty component first.
4. Investigate and isolate regressions, including interactions across
   component boundaries.
5. Reassess the evidence after material changes and repeat affected checks
   before carrying the claim forward.
6. Announce changes to coverage or the end of support explicitly.

These conditions set no repair deadline, mandatory test cadence for every
release, indefinite backward compatibility or automatic release veto.
Existing validation and delivery gates still apply. The draft assigns no
people and publishes no claim. Each reference Host has one Static validation configuration. Expanding I4 still requires an
explicit decision.

Record the inputs **actually linked**, including any foreign archive,
configuration defines and its copy or borrow convention. If only a C archive
changes, repeat the affected lifetime, completion and stop checks before
carrying a claim forward. Preserve unrelated evidence with justification.
An unchanged Swift package version alone cannot establish equivalence.

## Public API Impact

Expose a supported construction path for a preset and public extension
contracts for custom components. The author supplies the declared UI,
UI services, resources and overrides. A preset documents its actual assembly.
The following names illustrate responsibilities under Q01–Q03.

| Candidate operation | Responsibility |
| --- | --- |
| Assemble | [Validate, construct and verify](#public-assembly-operation) the selected inputs together. Return the inactive assembly only after success. Preserve [setup outcomes](#declared-needs-and-setup-outcomes). |
| `start()` | Product or runner synchronously activates once and observes the result before any frame. Success exposes initial UI demand. |
| `onWorkAvailable(reason)` | Signal `.ui` or `.shutdown` without a required return value. [Platform integration delivers service](#shutdown-delivery). Shutdown takes precedence. No synchronous reentry. |
| `service()` | Recheck the live session. Retire at a safe boundary if required, otherwise admit at most one eligible step on the scheduled UI turn. Report the exact outcome, pending session work and completed stop when applicable. |
| `requestStop()` | Signal orderly shutdown of an active session, including during service. Repeated requests are idempotent. Host can require shutdown independently. Keep servicing until completion. |

A demo `run()` can hide the same synchronous call. The exact Swift signature
remains Specification work. [FW-066](../future-work/fw-066-asynchronous-host-startup.md)
records when to reconsider a separate start request or resumable activation.

Use direct conformance for existing components when semantics match. A thin language bridge can translate a borrowed driver handle, region, layout, storage and completion context. Document whether the bridge copies or borrows storage and who supplies it. A C-compatible source adapter is a candidate. A stable binary ABI requires a demonstrated independent binary consumer. Exact visibility, Swift types, error representation and product split remain under review.

### What each consumer can observe

| Consumer | Proposed surface | Deliberate limit |
| --- | --- | --- |
| Application author | Portable view and action definition, selected preset, validated resource binding, allowed overrides, first-screen result | No handwritten framework offsets, internal modules or board types in the portable UI. |
| Integration author | Independent adapter and source bindings, typed transport and capability contributions, requirements on borrowed services | A supplier cannot grant itself access to another owner's bus, screen or storage. |
| Firmware or native loop | Only the [device operations supplied by this assembly](#participant-access-after-assembly), if needed | No general mutable access to session participants. A device operation cannot grant a UI step. |
| Product loop | Startup authority, work notification, UI scheduling, serialized service, pending presentation, deadlines from the integration and completed stop | Preserve exact owner rejections. Maintain backing and service until retirement, including after a terminal fault. |
| Test driver | Same supported assembly and step, controllable clock, input, recording target, completion delivery and optional [modeled presentation control](#deterministic-replay-across-bindings) | No privileged imports, direct model mutation or bypass of presentation eligibility. |

## Capabilities Impact

**Q03/Q04 maintainer direction · 2026-12-23.** Keep
[two operations](rfc-006-capability-system-architecture.md#resolution-and-evaluation-amendment--2026-12-23)
in the independent `GiftUICapabilities` module.

- **Capability Resolution.** Each participant supplies its own typed facts.
  Assembly Validation alone invokes the resolver for the configured stack,
  once at its designated stage. An earlier failure skips resolution. The
  factory supplies independent constraints and verifies the actual binding.
  Publish only after all mandatory checks succeed.
- **Requirement Evaluation.** During assembly, apply the declared requirements
  and permitted alternatives to that same snapshot. Match each candidate to
  its validated workload and resources. Require coverage for every declared
  use. Report permitted substitutions. Host Core performs no capability selection.

**Maintainer decision · 2026-12-26 · Option A.** Fix the implementation
for each declared component use when assembling the Host, before startup.
Distinct uses can retain different choices. Execution respects current
authority and the recorded choice. Navigation, branching and frame
production never reselect an implementation. Changing that
choice requires fresh assembly.

The [general declaration and composition model](../reviews/rfc-013/q03/capability-composition.md)
under review applies to GiftUI-defined families. A supplier can contribute
through known roles. Assembly accepts no provider-defined family or change
to the official vocabulary or rules ([FW-050](../future-work/fw-050-provider-defined-capability-families.md)).
Existing ADR-017/019 and SPEC-004 require one
immutable effective snapshot before the first run cycle; operational health
changes do not renegotiate it. A changed component, policy, extent or resource
configuration requires fresh validation and a fresh Host. Navigation within the validated
workload does not change that stack.

Probe-dependent facts remain unresolved **before activation**. No partially
usable snapshot reaches an active runtime. The recommended candidate is a
separate, explicitly fallible probe/attachment phase that establishes required
facts, followed by existing pure resolution and reconciliation before admitting
work. Review this against SPEC-015 construction order without introducing
side effects into its pure validator. Missing mandatory stack
capability or an unmet declared UI need prevents Host activation.
The selected variant stays fixed for the assembled Host.
Device faults follow the health and failure contracts.

### Independent endpoint validation

**Q04 maintainer decisions · 2026-12-26.** The [joint review and checks](../reviews/rfc-013/q04/README.md)
cover the validator and preset bootstrap together. This changes proposed
inputs and the handoff to construction. Current SPEC-015 remains in force.

The [Pi](../reviews/rfc-013/q04/README.md)
and [nRF](../../Sources/SignalAnalyzerTargetHost/StaticSignalAnalyzerNRFAssembly.swift)
assemblies obtain an effective value when preparing the endpoint input.
The [common validator](../../Sources/GiftUIHostConfiguration/CheckedMVPHostConfigurationValidator.swift)
also invokes the resolver. An [isolated check](../reviews/rfc-013/q03/capability-system.md#проверка-числа-вызовов)
with synthetic storage audits counted two invocations on success for each
assembly. With both an invalid graph and a missing display contribution,
the preliminary call caused a capability failure before the graph check.
Production startup on the targets remains unmeasured. Removing the first
call without replacing its input would leave the equality check without
an independent expectation.

Use the following direction for the draft amendment to [SPEC-015 construction](../specs/spec-015-host-configuration.md#construction-and-validation)
under Q04. Stage numbers below refer to the current contract. The
[Q03 direction](#construction-dependencies) removes the generic graph
stage from the target design. Preserve the relative order and first
failure of the remaining checks. Exact numbering belongs to owner review.

1. Before validation the platform owner exposes a bounded preparation
   observation scoped to the exact assembly inputs and binding. Distinguish a pending probe, failure
   and a completed observation in the preparation outcome. None requires
   a public Host report. Reject a late result for an expired binding.
   The authorized platform owner supplies any required probe result with
   binding identity and validity. It owns provisional cleanup. Missing
   mandatory facts prevent dependent activation. The pure validator performs
   no probe, foreign callback or live construction. Pending evidence and
   failed acquisition are preparation outcomes. A completed negative
   observation is a fact the resolver can use. The product may explicitly
   exclude an optional path before validation only when the remaining stack
   is demonstrably safe without that probe. Preserve "not checked" separately from "checked
   and absent". A fact needed for shared resource safety is mandatory.
   A late result cannot amend a live snapshot.
2. Validate the selected profile and storage audit, exact text
   resources and complete mandatory workload. In the proposed extension
   below, check each permitted implementation against
   provisioned limits. Each provider declares only paths it can realize.
   At stage 5 consume exactly four contributions and resolve once. The
   existing required raster gate retains all five operation bits.
3. At stage 6 compare the result against independently supplied factory
   constraints on extent, format, layout, limits, submission lifetime,
   handoff, text realization and health ownership. Preserve exact equality
   for the selected projection. Independently validate the endpoint's region
   capacity, stroke workspace and work limits, including facts absent from
   the effective value. A mismatch fails without another resolution.
   Copying the result into both sides hides mismatches. Complete action/model, input/wake
   and applicable policy checks before constructing live owners. The current
   SPEC-015 policy check remains part of the [migration](#product-response-after-return).
4. Before dependent use confirm the constructed binding still denotes the
   probed device and the actual shared health owner. A reopen that invalidates
   the proof requires retirement and fresh validation even if all descriptor
   values match. This construction check performs no second resolution.

**Keep the checked projection through construction.** The current
[validator input](../specs/spec-015-host-configuration.md#types--apis)
and [preset bootstrap](../../Sources/GiftUIHostConfiguration/HostPresetBootstrap.swift)
both expect an endpoint that already contains an effective value. Replace
both requirements in the proposed contract. Before validation supply
inert factory data, with one entry for a fixed preset. If multiple paths
are supported, the selection must identify exactly one matching entry.
Check required operations and stream lifetime against independent owner
facts. Do not copy requirements into evidence of producer support.

Stage 6 retains the full checked projection together with the stage 5
selection. Release this binding to construction only after all required checks succeed.
The factory must account for the same configuration, evidence, owners and
access grants. Compare the constructed endpoint to the retained projection,
including limits outside the effective snapshot. No caller-supplied second
expectation can replace it. A mismatch retires the partial instance before
publication. Keep the checked projection internal to assembly.

In an [isolated bootstrap check](../reviews/rfc-013/q04/README.md#передача-конфигурации-фабрике),
validation used a tile-visit limit of 80. The factory audit reported 79.
Bootstrap rejected that change when the separate expectation remained 80,
but returned a constructed instance when the expectation also became 79.
The proposed contract must reject both changes.

**First failure.** For inputs that reach pure validation, preserve the
stage order through the assembly wrapper. Carry fallible preparations such
as the storage audit to their owning checks. Under current SPEC-015 a bad
graph takes precedence. In the target design a storage capacity failure
still precedes a missing contribution. A bad mandatory workload precedes a
factory descriptor mismatch. Do not collapse descriptor construction
failure into a capability invariant error. A raw adapter rejection before
typed insertion is distinct from a missing role in a representable buffer.
See [RFC-006 on precedence](rfc-006-capability-system-architecture.md#q04-mixed-failure-precedence)
for the separate question within the resolver.

For example, a full-surface realization needing up to 240 damaged rows in
one payload cannot use a target capped at 16 regions per payload. Where the
current contribution vocabulary can express that exclusion, the responsible
provider omits the infeasible realization before preference selection. A
separately valid tiled path can then win. Where a restriction cannot be
expressed, reject the incompatible selection at stage 6. Q04 asks the owners
to review how to encode such restrictions without a second resolver or a
Host-local ranking policy. Recheck with only the infeasible full-surface path.

An alternative keeps the effective input type and lets the capability owner
produce a restricted expected projection from independent facts. This preserves
the validator signature but adds a second construction path that could be
mistaken for authority to advertise support. Prefer the factory constraints.
Test the full path with insufficient storage and a missing display
contribution together (storage failure, zero resolver and factory calls),
a stage 6 mismatch (one call), and successful internal snapshot reads (one call total).

### Root view and navigation

**Q04 maintainer decision · 30 December 2026 · EI-003 / REQ-12.** The
application supplies its root view. That view and its descendants use
application state to navigate among dashboard, details, settings and other
content. Host Core coordinates the session without a Screen abstraction,
a screen registry or a screen admission request. Navigation requires no
new Host operation. Ordinary lifecycle, input and resource checks still apply.

The earlier draft at `d6678549` proposed rejecting a requested screen
before its body ran to keep unrelated content usable. The same optional
feature can occur inside the dashboard without a navigation event. A
screen request cannot establish where that branch becomes known. Separate
[conditional UI](#ui-requirements-and-conditional-use) from navigation.
This decision leaves the first-frame and failed-activation migration in
[Q01](#first-frame-after-startup) unchanged.

### Declared needs and setup outcomes

**Q04 maintainer direction · 30 December 2026 · C04 / R6-08.**
The client declares the behavior it needs. Each component defines its
permitted implementations and preference order. The stack evaluates the
complete set of declared needs. The resulting success, substitution notice
or error informs the caller without asking it to choose an implementation.

| Result for the complete workload | Setup outcome |
| --- | --- |
| All preferred implementations fit together | Proceed with those choices. |
| A preferred path fails but a permitted alternative meets all required behavior and fits with the other uses | Report the affected use, reason and selected alternative. Proceed without client intervention. |
| A required behavior, resource bound or joint guarantee cannot be established for any permitted combination | Fail assembly or startup before activation, with the limiting reason. No partial session. |

Reject known incompatibilities at the earliest applicable check. Build
tooling can diagnose fixed inputs. When hardware evidence is needed,
obtain it during setup before dependent validation. Preserve a single
resolution at the designated assembly stage. A failure during synchronous
startup follows failed-start cleanup. Do not wait for the first frame or a
future branch. A substitution notice cannot displace the first failure or
turn incomplete validation into success. Keep reporting bounded on Static.

**Change from `d6678549`.** The previous draft kept rejected uses in a
running Host to preserve unrelated UI. That required a later refusal
boundary for conditional content. The new direction validates the declared
set together. The [A/B/C comparison](../reviews/rfc-013/q04/README.md#проверка-наборов-требований)
records the impact on [PROPOSAL-007](../proposals/proposal-007-external-application-integration.md#configured-host-obligations).
Scrolling remains illustrative. The required raster startup gate and
Analyzer workload remain intact pending owner review.

Use [the selected order of alternatives](rfc-006-capability-system-architecture.md#q04-composing-requirements)
for each use. Correlate the validated composition, use, variant,
workload and resources. A semantic pass for one and a workload pass for
another cannot authorize either. Check structural identity, action and
input bounds, exact text resources and capacities. If old and new content
can coexist, validate the combined peak or forbid that overlap. Two
separately valid six-operation workloads can exceed a ten-operation limit
during a transition. A malformed shared manifest or missing mandatory
resource remains a composition failure. An over-budget implementation
cannot be selected. If it was the last permitted choice for a need,
the assembly fails.

**Q04 reporting · option C deferred · 30 December 2026.** At `5c6736ca`
this section left a general public report open for design. The maintainer
chose to develop [option C](../future-work/fw-069-capability-inspection.md)
with the first tool that needs it. A successful setup and an empty log cannot reveal every
capability change. For example, C alone runs silently with either adapter.
Keep the ability to compare effective limits in the integration evidence
for EI-006. No general report, public Host snapshot or separate inspection
operation is required for the current design.

Keep the setup outcomes above available to the caller even when optional
diagnostics are disabled. Attribute a substitution or rejection to the
affected requirement and limiting participant in the actual configuration,
including overrides. Keep the internal effective result and checked choices
with their owners. No extra history or reporting duty falls on Host Core.
The maintainer also deferred notice delivery to [FW-069](../future-work/fw-069-capability-inspection.md#substitution-notices).
The scroll fixture specifies an observable outcome. Design the mechanism
when a supported component first needs to report a substitution.

The [configured Host obligations](../proposals/proposal-007-external-application-integration.md#configured-host-obligations)
remain in force. Record effective facts and limits alongside the build
inputs and actual observations. Separate configured values, probe evidence,
policy, operational health and verification claims. Two units with the
same settings can yield different observations. Preserve the relevant unit
and probe context in the evidence. Agreement with a tool remains unverified
until compared on the same inputs. Deferral grants no evidence credit.

**Pass 3 thought experiment (prediction).** An indie developer replaces a
vendor preset's scrolling adapter with a conforming region-only adapter. The
vendor knows controller features; the developer knows the actual binding.
Publishing the union of declarations would falsely admit the screen although
both vendors honored their local contracts. Resolve only end-to-end exposed
behavior, invalidate affected evidence, and require Q04 vocabulary review.
A capability pass cannot certify memory fit when the new driver's cost is
unknown; QA replay and a commercial shipping decision need different evidence.

### UI requirements and conditional use

**Q04 maintainer decision · 2026-12-29 · Option C for declarations.**
The [declaration boundary](../reviews/rfc-013/q04/public-contract.md#граница-декларации-требований-ui)
complements the [four selection and validation decisions](../reviews/rfc-013/q04/README.md#четыре-решения-для-rfc)
and the fixed choice per use. The same rules apply to presets and manual
assembly.

1. **Declare behavior.** Each component defines its semantics and ordered
   alternatives. A strict component excludes weaker implementations.
   [Frontend](rfc-002-giftui-mvp-layered-architecture.md#portable-ui-declarations)
   prepares bounded information about uses, including multiplicity,
   simultaneous demands and alternatives. It can use type hints. The
   application and component suppliers provide any missing guarantees
   needed by a candidate. The integrator need not restate component policy.
2. **Bind before validation.** Composition associates each alternative with
   its workload, assets, capacities and participant guarantees. Capture
   bounded immutable data once. Assembly Validation evaluates these inputs
   without calling client code, evaluating a body or inferring identity from
   a type name. Host Core never traverses views or derives requirements.

**Incomplete information.** Apply [Q06](../reviews/rfc-013/q06/README.md)
to each dependent check. An opaque component can supply a bound covering
all permitted states. Check available facts and reject contradictory
claims. If layout is unresolved, require a guarantee covering the admitted
range. Missing evidence rules out the dependent path. An adaptive component
can use a declared redraw path with independent evidence. A strict hardware
request cannot. Reject assembly if no eligible path covers a declared
need. Runtime still enforces the validated limits.

**Q04 maintainer decision · 30 December 2026 · [client boundary](../reviews/rfc-013/q04/public-contract.md#выбор-графической-реализации).**
The application declares UI needs. The stack selects a conforming
implementation at assembly or rejects the requirement with its cause.
The component defines permissible alternatives. A client-side availability
test or implementation switch would duplicate selection and couple product
logic to graphics support. This scope provides neither. GiftUI has no
model of which product features are essential or expendable.

An ordinary conditional controls presence. An initially false branch
still contributes its declared requirements. Cover all supported states
with fixed per-use choices. Exclusive branches need not reserve their
sum when access lifetimes exclude overlap. Never silently omit a component,
publish partial UI or use a client availability check to establish safety.

If execution exceeds declared bounds, apply the existing owner containment
and [Q01 frame rules](#frame-failures-and-containment). This is separate
from known incompatibility during setup. The [public result format](rfc-006-capability-system-architecture.md#q04-public-result-proposal)
remains a separate question.

**Shared constraints · 2026-12-29.** Validate each declared combination
against the joint behavior, peak workload and access lifetimes. Two
simultaneous strict requests cannot share one hardware scroll window.
A declared combination assigning hardware to the strict use and redraw
to an adaptive use can pass if both fit together. Mutually exclusive
branches may reuse the window only after prior access ends.

Keep the declared order of complete alternatives. Unproven compatibility
excludes that alternative. Tree traversal order grants no priority.
[FW-007](../future-work/fw-007-cost-aware-capability-planning.md#competing-uses-at-assembly)
defers automatic search and arbitration between competing uses. Assembly
need not invent combinations or prove that no possible assignment fits.

**Static discovery review · 2026-12-26.** [SPIKE-076](../spikes/spike-076-static-requirement-discovery.md)
found that inferred types can supply conservative bounds without executing
a body. Prepare bounded data before pure validation. A public static member
can run arbitrary client code. Limit both depth and total work, keep
occurrence multiplicity and distinguish unknown structure from zero demand.
No generated occurrence graph, active branch or client callback becomes a
validator input. Runtime retains topology and enforces actual limits.

Verify one compatible assignment across all supported states of the
assembly. A different feasible assignment for each state is insufficient
if a shared component would need to switch. Live reselection is deferred
to [FW-051](../future-work/fw-051-component-reselection.md). The exact representation and Static costs
require owner review. [FW-006](../future-work/fw-006-generated-target-configuration.md#optional-ui-workload-bounds)
records when to investigate generated bounds.

Exercise the [authoring cases](../reviews/rfc-013/q04/public-contract.md)
with a portable client and an integration adapter. A result from another
assembly grants no authority even for identical root types and settings.
Exercise navigation and a nested conditional independently. Observe parent
evaluation, child construction, child body, Canvas and dependent operations
separately when reviewing the conditional boundary.

## Backend Impact

Keep rasterization and endpoint/session machinery reusable. The recording adapter and physical adapters consume the same region contract. The adapter states whether it copies or borrows pixels, its completion context, and what happens on refusal. Input and touch calibration remain with platform services. A display vendor can exercise one adapter against two transports. The board owner supplies hardware defaults and arbitration. Validate a multi-supplier configuration with both display and input on a shared bus.

## Static / Embedded Impact

Compose a bounded stack with explicit buffer capacities and backing lifetime. Specialization or generated bindings may be appropriate. List all generated and manual inputs. The required Static path uses no heap and needs no runtime discovery or OS event loop. Test construction, callbacks, wakeups, failures and shutdown with the Embedded compiler. Record executor or interrupt-context transitions and demonstrate that a queued completion cannot reference expired storage.

## Performance

Bounded progress matters to an application that shares its scheduler with the UI. Review whether an update can yield while presentation is pending and whether a completion can wake the scheduler. Trace-based tests can demonstrate these behaviors. Update duration, transfer throughput and bridge overhead are useful future measurements. Selecting benchmarks and setting numerical targets belongs to optimization work once workloads and instrumentation are available.

The optimization work above leaves the existing [iteration gates](../iterations/iteration-004-backend-and-application-integration.md#success-criteria-and-validation)
intact. Under I4-AC-012 the final Analyzer must sustain at least
30 continuous seconds at 80 events/s with a four-FPS target cadence, without
loss, reordering, duplicates, stale facts or capacity rejection. Retain the
SPEC-001 timing, coalescing, state and frame checks. Device claims require
the actual connected Pi and nRF artifacts.

## Memory / Binary Size

Expose the owner, region, declared capacity and lifetime of storage where known. A borrowed reference identifies its originating reservation. An opaque driver may declare its private cost unknown. For example, a 240 × 320 tightly packed RGB565 frame occupies 150 KiB by construction. This is a property of that buffer configuration; whole-application RAM depends on additional reservations and lifetimes.

Preserve finite, zero-heap Static operation. The integration design must make explicit storage and lending possible. The accepted Proposal defers new numerical consumer ceilings until representative workloads, controls and instrumentation exist. This does not waive existing component or target limits in accepted ADRs/Specs (including SPEC-004), finite zero-heap execution, or resource safety. Automated attribution and new consumer budgets belong to resource-accountability work; unavailable measurements remain unknown.

Resource publication distinguishes requirement, provision and evidence. Each
reservation identifies origin, owner, aliases, required/supplied capacity,
alignment, memory/access domain, phase lifetime and release condition where
relevant. Count one allocation once; shared or overlaid storage requires a
proof of non-overlapping accesses, not equal pointer values or equal capacity.
Include bridge staging, callback records and activation/retirement overlap.
Account for bounded control flags, retained failure evidence, readiness and
pending intent without requiring a second queue or a retained frame.
Report unknown driver costs explicitly. Apply the
[Static allocation boundary](#static-allocation-boundary) when reporting
framework, integration and target results separately.

Use the applicable target budget, including the 196,608-byte aggregate
ceiling where required. Account for construction, failure and destruction,
main and interrupt paths, guards, alignment and all other RAM once for
the actual linked image. I4-06 defines the Static guarantee and its evidence.

## Alternatives

| Choice                                             | Why consider it                                                                                                                           | Trade-off and discriminator                                                                                                                     |
| -------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| Preset factories or explicit typed assembly        | Factories simplify known boards. Explicit assembly fits product-owned firmware.                                                           | Compare both using the same application-substitution scenario and adapter. Prefer shared lifecycle machinery if it keeps setup smaller and supports component replacement. |
| Mandatory caller allocator, preset-only storage or preset defaults with concrete loans | An allocator can centralize pool policy. Fixed backing simplifies setup but can force duplicate buffers on existing boards. | Choose preset defaults with concrete loans. Up-front reservation can increase idle RAM. Compare that cost with first-use latency and the risk of a late refusal before adding allocation policies. |
| Host runner or application-driven service | A runner simplifies desktop integration. Firmware retains scheduler authority. | Both use the same activation, runtime and teardown. Check responsiveness during transfers. |
| One session clock or clocks bound to consumers | A common scale simplifies comparisons but couples unrelated devices and forces a clock into event-only assemblies. | Bind clocks where required. Verify comparability only where values cross a boundary for comparison. |
| Central device plan, autonomous participants or integration-owned progress | A single plan simplifies a sleeping loop. Mandatory registrations add lifetime and storage obligations. A polling adapter may need neither. | Working choice — let the assembly use autonomous progress or direct calls and optionally combine deadlines in the runner. Verify an opaque preset and a shared firmware loop. |
| Validate inside Host Core or at assembly | Core could check inputs at activation. A separate validator can also check inert inputs in tests and tools. | Choose Assembly Validation. Keep checks for actual binding identity at construction and access validity during use. |
| Common resource provider, independent local contracts or local contracts with shared rules | A provider centralizes discovery. Local contracts preserve specialized constraints. | Choose local contracts with shared rules. Two locally valid components can still disagree on capacity, identity or the lifetime of a shared allocation. Check those relationships at assembly. |
| Build UI at startup, in ordinary execution or through a separate mount | Eager construction exposes UI failures earlier. Ordinary execution reuses derivation. A separate mount could enable independent replacement. | Choose ordinary execution. Require a concrete replacement or prewarming need before adding another lifecycle. |
| Host tracks graph presence or consumes owner outcomes | A flag exposes first construction but duplicates publication state. Scoped outcomes preserve the actual reason to act. | Test first failure, a published empty screen and publication without display. Use Frontend outcomes. Reject a Host graph-presence flag. |
| Explicit synchronous start or authorized first service (earlier option B) | Direct start separates setup cost and failure from scheduling. B needs fewer calls if registration itself grants authority and guarantees the first turn. | Choose explicit `start()`. A runner can call it on a dedicated turn without granting activation rights to an early poll. |
| Stop intent during activation | A finishes authorized activation. B checks for stop only at the return boundary. C checks between participants and can skip later effects. | Choose A. B still incurs activation costs. Both B and C require synchronized delivery and a decision at the transition to active. Neither interrupts an in-flight driver call. |
| Reject, defer or terminate on a nested public call | Deferral needs storage and replay rules. Termination would discard a usable session after a proven rejection. | Reject before effects with an explicit result and optional warning. Preserve authorized stop signals. A warning alone would hide the result when diagnostics are off. |
| Separate requestStart followed by service (earlier startup option A) | An already registered owner may need a later grant from a different context. | First test posting start to the existing owner. A new request adds pending state, cancellation, stale-grant handling and observable completion. It gives no bound on activation cost. |
| Resumable activation | Could let one executor progress a mandatory prerequisite during startup. | Reconsider only if preparation outside activation cannot satisfy that dependency. Specify continuation storage, wake, cancellation, progress and partial cleanup first. |
| Platform-owned delivery, posting acknowledgement or Host supervision | Acknowledgement can expose a failed post but cannot ensure execution. Independent supervision requires another source of progress. | Choose platform-owned delivery. The product controls its executor. A failed post gives Host no safe alternate authority to run teardown. |
| Client-only stop or immediate teardown in the detecting callback | The former centralizes product policy. The latter attempts immediate release. | A missing client stop can strand an idle failed stack. A callback can wait for itself. Prefer immediate containment with service at the first safe boundary. |
| Drain or confirmed cancellation                    | Draining supports existing drivers. Cancellation can shorten shutdown when hardware guarantees quiescence.                                | Test both with delayed callbacks and a borrowed bus, including a driver without cancellation.                                                   |
| Direct conformance, source bridge or versioned ABI | Direct conformance minimizes glue. A bridge accommodates an existing driver. A binary contract may help independently shipped components. | Exercise two integrations and record ownership, copies, allocation and deployment needs.                                                        |

Additional common-boundary alternatives:

| Candidate | Benefit | Cost and recommendation |
| --- | --- | --- |
| Minimal public wrapper over existing reference Hosts | Small extraction, less new design | May preserve application-specific assembly. Check whether a client can replace the display without changing framework code. |
| Fixed universal raster pipeline | Simple reference implementation and predictable slots | Makes pixel storage mandatory even for a conforming non-raster endpoint; keep raster structure inside its subsystem |
| Arbitrary graph / runtime plugin registry | Broad runtime variability | Requires unbounded discovery, compatibility and lifetime machinery unnecessary for accepted cases; prefer bounded typed assembly plus presets |
| Semantic coordination with focused raster extension seams | Reuses owner algorithms while separating product authority | Review actual inputs, access and retirement under Q01–Q04. |
| Explicit or generated construction graph | Supports automated topology analysis | A parallel description can drift from actual inputs. Deriving it requires tooling. [Use concrete composition](#construction-dependencies) and verify remaining obligations directly. |

These choices concern different stages. Use typed composition at construction,
a bounded concrete instance during its lifetime, and the same opportunity
protocol for a platform runner or an external driver. A mandatory frame
intermediary adds a logical forwarding step and another place to enforce borrow and error
semantics. A specialized wrapper can have zero additional storage when the
compiler eliminates it. Compare emitted code size, stack, allocation and
call counts before assuming elimination on either Static target.

## Rejected Approaches

The prior candidate assessment recorded a no-go for its specific operation-major transfer strategy under the 4 MHz timing assumption. That disposition has limited applicability. The alternatives above have no documented review rejection for the proposed Host.

## Compatibility

Preserve portable imports and observable runtime behavior across Static targets. Keep existing data, state and action interpretations and one-shot handoff behavior. Public API and binary stability guarantees for new integration interfaces remain open. A target profile records versions and the scope of its verification.

### Application migration and substitution

Classify existing integration code as reusable framework assembly,
application-owned behavior/bindings or instrumentation. Replace the client
application through the public boundary while keeping Core, Host internals and
reusable adapters unchanged. Document permitted assembly inputs; changing them
must not require handwritten framework storage offsets or copied bootstrap code.

Use the public package and Analyzer checks for I4. Qualify the actual
integration against the new owner contracts. The application-substitution
check below is available when a second application exists. It is not an
I4 prerequisite.

## Testing Strategy

| Workload | Checks and evidence |
| --- | --- |
| Public access and external adapter integration (EI-001–003) | Build portable presentation from a clean package across the three Static configurations. Exercise Analyzer and substitute the recording adapter through documented inputs. The runner checks state and actions. The adapter captures submitted pixels and buffer release. Inspect the responsibilities of the application author and adapter integrator under EI-003. |
| Analyzer lifecycle (EI-004) | Inject startup failure after partial acquisition, submission refusal, delayed completion, frame abort and stop during DMA. Check storage release, callback quiescence and subsequent use of the shared bus. Exercise external and platform-driven execution. Qualify the actual application entry points. |
| Usability and release reconstruction (EI-005–006) | Have another developer follow each guide, replay pause/resume with scripted input and test clock, capture at fixed logical times and locate the first device divergence. Apply a peripheral override and update one dependency. Compare profiles, capabilities, cost and support claims. |
| Transport reuse and handover (EI-007–008) | Send the same region via two transports using unchanged adapter and view sources. Record wiring, declared copy behavior and completion. Give an independent maintainer the package, release authority and checks. Have a separately built client application adopt the resulting version. A local release rehearsal is sufficient. |
| Configured Host obligations | Keep the controller fixed and build a fresh assembly per adapter. Distinguish pending and completed probe observations. Track tool comparison under FW-069 until exercised. On the region-only configuration reject a set requiring hardware scroll. With an adaptive use and independent content, verify the substitution notice and successful operation within the joint budget. Test pointer races and cancellation, resource identity, a borrowed alias and unknown driver cost. Reproduce component versions and board revision from a clean checkout. |

Label results by source revision, compiler, flags and configuration. Record host rehearsal, target compilation and connected-device observations separately. Capture logical ordering under deterministic replay and label physical observations with their device configuration. These are planned checks. No qualifying runs for this revision are supplied.

### Assembly Validation checks

For [composition inputs](#composition-inputs-and-effective-configuration), compare
the preset and explicit routes with equal concrete inputs. Expect the same
ordered validation outcome. Change the preset default and then the workload
independently. Trace which setting changed and why. Replace the device
between preparation and use while preserving every setting. The previous
grant must remain unusable for the replacement.

Replace Input on a shared display bus. With private driver settings hidden,
check that the owner can establish compatible access or identify the missing
guarantee before use. A preset's permission to replace Input supplies no
evidence of arbitration.

Use the [Q05 budget cases](../reviews/rfc-013/q05/README.md#проверка-на-общем-бюджете)
to check that resource evidence stays with the same variant. Reject an
over-budget required path with its limiting amount. Skip an over-budget
implementation if a permitted choice fits and report the substitution.
Reject the assembly when the last permitted alternative exceeds capacity
by one operation. No case changes limits or invokes a second resolution. Withhold
placement evidence and verify that the cause differs from insufficient bytes.

Compare equal derived and explicit limits. Reapply the original product
inputs after a workload change and verify that the fixed limit stays fixed
while the owner recomputes the derived one. Use an Analyzer workload requiring
model capture. Pin its capacity to zero and require rejection without
resizing or construction. Repeat with missing derivation inputs and verify that no incomplete configuration
reaches validation. With equal configuration values, change only an input
requirement and check that the previous verdict cannot admit the new workload.

Run the same inputs through a preset and explicit assembly. Compare the
ordered failure or report. Count zero factory calls on rejection and one
construction and audit on success. Introduce a mismatch after construction
and check cleanup before exposure. Separately replace a device with an
identically described one or revoke access between probe and use. Require
the binding owner to catch the change even when report equality succeeds.

After a successful assembly, change the workload beyond capacity
and assemble again. Expect fresh rejection and zero factory calls. Separately
wire the external poll operation to another Input with identical settings.
Require rejection before either route escapes, or show that the assembly
cannot express that substitution. On success withhold `start()` and check
that assembly alone left the session inactive.

### Resource substitution checks

For a 320 × 4 RGB565 tile, compare the preset's 2,560-byte raster reserve
with an equally suitable BSP loan through the adapter. Keep the workload,
validation order and frame output identical. Offer 2,559 bytes and check
for a pre-activation raster shortage. Separately fail a later acquisition
after a valid loan. Verify one return after last use on rollback and on
normal stop. This example covers the tile payload alone.

With the same workload and adapter, withhold only the driver's private
cost when no required limit depends on it. Expect the same startup outcome
and leave the total unknown. Then remove the only guarantee that the
driver finishes reading before return. Verify that no synchronous loan
reaches the driver, including in the recording test.

1. Keep the preset and workload fixed. Substitute an endpoint with a
   different declared in-flight byte limit. Reject a mismatch in either
   direction at the endpoint stage. Repeat with an earlier text error and
   preserve the first failing stage. No driver starts during validation.
2. Keep the declared limits equal and invalidate the underlying binding.
   Detect loss of the validated backing before use. Verify that changing
   private storage behind an otherwise conforming adapter requires no
   change to Host logic. Recheck affected resource and lifetime evidence.
3. Give two consumers individually sufficient views of one reservation.
   Reject conflicting access without a valid lifetime or arbitration proof.
   Count a permitted shared reservation once. Exercise rollback and stop
   with the other client still using the platform service.

### Inter-frame progress checks

Exercise [UI scheduling authority](#ui-scheduling-authority) with a manual
loop and a sleeping runner using the same stack.

1. Withhold the first UI grant after initial invalidation. Drive Input and
   Backend through the integration without entering Runtime. Grant one
   eligible step and check the first seal. Repeat with a different grant
   time and unchanged Host configuration. Model optional Input separately
   from the required SPEC-015 binding.
2. Start a step at 0 ms. Admit a post-seal fact at 1 ms, sample Input at
   20 ms and retire a DMA loan at 50 ms without a UI grant. Admit another
   fact behind the wake. At a 270 ms grant, check that both facts survive
   and apply once. This generic test misses Analyzer's current 251 ms
   deadline and cannot qualify that integration. Check its boundary and
   one tick beyond separately.
3. Keep the display busy through a granted update. Preserve the latest
   intent without spinning or replaying an action. Retire a completed loan
   even if the UI queue is full or closed. A refused derived UI fact
   cannot swallow the physical completion acknowledgement.
4. Deliver `.ui` at 10 ms and schedule a frame for 250 ms. At 40 ms
   require shutdown. Verify `.shutdown` interrupts the wait and service
   retires without entering Runtime. Repeat with no UI timer, a full UI
   queue, reversed notification delivery and stop racing with sleep.
   A queued frame call racing with stop must recheck control. Verify one
   teardown and reject stale callbacks after replacement. Separately
   inject an earlier device check without authorizing UI work.
5. On Static, compare direct polling in a firmware loop with a preset that
   hides polling. Check an autonomous configuration without external device
   operations. During an offer, deliver an earlier completion without a second
   mutable access. Observe it exactly once even if stop closes UI admission.
   Check scoped admission, stale callbacks, bounded storage and zero heap.
   Revisit mediation for a particular assembly only if a required operation
   cannot run safely. Record the failing trace.
6. With a single lower-owned copy slot, request another tile while the
   first transfer is in flight. Prove progress or a valid owner outcome
   inside the synchronous offer. A future call on the same blocked loop
   cannot free that slot. Repeat the last-access check during teardown.
7. In a negative test, suppress delivery after a terminal fault with an
   outstanding loan and no servicing turn in progress. Repeat with a
   successful post whose consumer stops running. Verify closed admission,
   the retained cause, no completed stop and no early release. Restore
   service through a previously scheduled UI turn. Expect no frame and
   one teardown after last access. Separately verify actual wake delivery
   on each reference integration during idle, saturation and product exit.
8. Exercise an event-driven fixture without a clock binding through
   startup, a UI grant and stop. Substitute an Input adapter that requires
   timed polling. Check its prerequisite before use and inject a sampling
   gap. Compare with a Backend-local timeout and a runner comparing two
   deadlines with different origins. Verify owner-specific handling, no
   premature release and no dependency on a clock in Host Core. Keep the
   Analyzer acceptance timestamps and controlled replay checks separate.

### Client independence checks

The [Analyzer dependency review](../reviews/rfc-013/q03/client-composition.md#проверка-независимости-от-analyzer)
records current workload validation, raster coverage and touch integration
constraints. Preserve the approved owner contracts pending review. Distinguish
changing the client alone from changing the UI workload or device requirements.

1. Build a local state-only button and an externally updated UI in fresh
   compositions using the same reusable Host and preset. For EI-001 the
   portable presentation imports only `GiftUI`. Keep client domain imports
   in the surrounding application. Inspect public signatures, generated code and
   imports. Fail on any requirement for domain types, factories, subscription
   hooks or a dummy source in GiftUI. Revalidate each UI workload.
2. Replace a repository with an in-memory implementation behind identical
   client UI declarations. Require no framework code, preset or validation
   change when UI requirements are identical. Count actual service creation
   and subscription calls through repeated body evaluation and replacement.
3. Exercise failed startup, stop before first UI work and terminal shutdown
   while the client's acquisition continues. Verify no stolen subscriber,
   no implicit source stop, no stale callback access and exactly one
   retirement of each UI binding. Repeat with diagnostics disabled.
4. With the same panel and orientation, move a control and replay the same
   raw touch at the same point. Require unchanged normalized coordinates
   and check hit testing against the eligible presented revision.

### Reference applications and driver evidence

General substitution and delivery have distinct oracles. These checks retain
[Proposal outcomes](../proposals/proposal-007-external-application-integration.md#success-criteria)
and [iteration sequencing](../iterations/iteration-004-backend-and-application-integration.md#delivery-order-and-gates).

| Claim | Required observation |
| --- | --- |
| EI-001/002/004 | Build portable presentation in a clean external package. Exercise actual Analyzer entry points with runtime-derived graphs on all three Static configurations. Replace only the display with an external recording adapter through the same assembly. Revalidate capabilities and reservations in a fresh session. Audit dependencies and removal of duplicated framework setup. Keep domain services in the application. |
| EI-006 | Build Analyzer from a clean checkout with a vendor preset and independent adapter. Run defaults and one documented peripheral override. Reproduce the trace off-board, then change one dependency and reassess evidence. Delivery allocation remains separate. |
| Foreign driver | Connect a real, already opened foreign-language driver through the public path. Exercise an admitted layout with padded rows or translate from it at the bridge. Compare row contents and sentinel bytes. Record copies, allocations, handle authority and completion context. Reject a hidden reopen or destruction of the caller's handle. |
| EI-007 | Run the same region through two compatible transports with unchanged adapter and portable code. Disable or instrument the first transport during the second run. Any access to the first transport fails the substitution check. Two same-language transports alone cannot prove the foreign bridge. |

### Deterministic replay across bindings

**Q03 · R6-07 · maintainer decision for the draft, 29 December 2026 · option B.**
For interactive replay the [assembly](#participant-access-after-assembly)
can expose a control specific to the test display. The runner chooses when
to advance the modeled display. The target checks the live binding, surface
and committed presentation revision before making that revision eligible
for input. A recording adapter can implement this contract directly.
Capturing bytes, accepting an offer and releasing storage each leave
eligibility unproven on their own. A recorder without this control can
still verify output and release.

The test control changes only the target's modeled display state. It cannot
stamp a contact, authorize a UI step or invoke an action. The ordinary local
gate checks eligibility at observation. Execution checks provenance at
submission and seal. Preserve source sequencing, cancellation, hit testing
and Runtime-only dispatch. Host Core needs no test mode. Physical targets
accept no modeled evidence. Record modeled eligibility separately and leave
physical visibility unknown in the replay log.

| Replay check | Expected observation |
| --- | --- |
| Commit A, capture its bytes and release the buffer. Send a down before modeled presentation and its up after confirmation. | Drop the down and cancel the sequence. Confirmation cannot revive it. |
| After confirmation, send a fresh down and up on an enabled control in A. | The ordinary path applies the action once. |
| Advance to B. Deliver a delayed phase from A or a late confirmation for A. | No retargeting to B and no restoration of A. |
| Recreate the target and reuse the revision number. Try the old control, then try modeled evidence at a physical gate. | Neither attempt establishes eligibility. |

**Migration.** Review [RFC-002 B10/B16](rfc-002-giftui-mvp-layered-architecture.md#modeled-presentation-in-tests),
ADR-033 and SPEC-009/011/014/015, including the first eligible revision.
Until the affected contracts are amended, interactive runs require a target
with physical eligibility. The new cases are acceptance checks for the draft.

Use the public assembly with the same application, workload and input
calibration. Bind a controlled clock, scripted observations, a recording
display and independently triggered completions. Drive the same authorized
opportunities as the native runner. Make the sequence inspectable at these
points without retaining borrowed operations.

| Injection | Compare at the next boundary | Failure signal |
| --- | --- | --- |
| Start and immediately request stop, then repeat with a device-only step first | Inspect UI derivations and publications through the test binding. Verify retirement independently. | A frame is required to stop, a loan leaks, or a device-only step constructs UI. |
| Delay UI work while the product model changes, let the client subscribe and change it again | First visible snapshot, ordered updates across the boundary and any earlier admission times | A change is missing, counted twice or silently retimed. |
| Admit updates on either side of the first seal, then discard the first candidate | Applied model values, staged observation cleanup and pending work if service remains permitted | A late change leaks into the frozen state, an applied fact is replayed or a discarded binding remains live. |
| Fail the same derivation with and without a previous publication | Cause, cleanup, permitted actions and behavior with diagnostics disabled | Host guesses recovery from a graph flag, or an active failure is reported as failed startup. |
| Register early, poll, then explicitly start before the loop | Activation count, initial invalidation, wake and first UI grant | An early poll activates, a callback reenters, the first wake is lost or device service starts the UI without permission. |
| Attempt duplicate start, service during startup or teardown, and stop during startup where the binding permits a safe attempt | Compare rejections, activation count and outer result with diagnostics enabled, disabled and full | Another owner call runs, startup is cancelled or the outer result changes. |
| Attempt nested service with UI work pending, then signal stop twice from an active action and attempt service again | Explicit rejections, unchanged wake on rejection, preserved shutdown, required finalization and one teardown | Work is acknowledged early, stop is lost, the action is replayed or storage is released inside the callback. |
| Inject actual owner reentry separately | Compare SPEC-009 and SPEC-015 causes, scopes and mandatory effects | A public warning replaces an owner failure or permits unsafe continuation. |
| Decline startup before the call, then try a stale runner binding after reuse | Activation count and authorization identity | Either path activates the session. |
| Product records stop intent in a successful registration callback or as activation finishes | Return active, request stop before the first UI grant, deliver pending notifications in either order and service once | A callback reenters Host, startup reports cancellation, a frame runs or teardown occurs twice. |
| Repeat with a registration that installs a callback and then fails | Original cause, partial effects and last access before return | Stop intent masks the error, a later participant starts after failure or cleanup needs another service call. |
| Start without a display opportunity, then keep the first offer busy | Activation count, initial invalidation, new model state and readiness before the next grant | Activation renders, busy ends the session, a stale frame is replayed or pointer input becomes eligible early. |
| Fault an idle session with a full UI queue and an outstanding loan, then request normal stop | Admission, cause, wake delivery, number of teardowns and last read | Another user handler runs, a second stop is necessary, cleanup occurs twice or the loan returns early. |
| Hold a contact while a second screen becomes eligible | Original observation, admission and sealed sequence, resulting action | A stale contact activates the new control. |
| Refuse before transfer, then allow a later opportunity | Mutation count, semantic publication, pending intent and offer provenance | An action is applied twice or the old body is retained. |
| Fail production before any transfer immediately after a previously accepted offer. Repeat with a spurious `.accepted`. | This offer reports no transfer. Apply ordinary failure mapping or flag the invalid pair, respectively. Neither commits. | A previous transfer leaks into the new offer or a false acceptance commits. |
| Complete a valid zero-damage offer with no payload | Accept and commit once without a transfer of bytes. | Requiring a payload rejects a valid frame. |
| Fail production after four accepted regions. Repeat with the last read complete and with a permitted backend-owned transfer pending | Same accepted handoff, producer cause and mandatory containment in both cases. Check payload release separately. | A late refusal, a second logical commit or reuse before the last read. |
| Delay retirement while advancing the clock | Last read of each loan, driver service, availability for reuse, visibility if known | An idle UI prevents progress or acceptance alone is used as proof of display. |
| Inject startup failure or stop with an outstanding callback | Primary cause, finalization, release and a successful second bus client | A late callback touches the returned context or the shared bus is reset. |

Report the first differing step with the tested profile and the exact
observation from each run.
The test driver owns any trace storage. A run with observation disabled must
make the same decisions. The shipping Static path requires no full trace.

### Evidence from the December stress tests

The [reproduction record](../reviews/rfc-013/checkpoint-4/evidence.md)
reports 239 passing selected tests in an isolated macOS build. A separate
adapter test falsified two assumptions. At 240→320 scaling, two adjacent
pixels produced AAB as one run and ABB as two runs. An invalid second run at
x=240 passed the writer, left a prefix in memory and returned
`failureBeforeAcceptance`. This was a memory sink. Reachability from a
valid production stream, physical visibility and an application retry remain
unproven. The full build was blocked. No target qualification follows.

For T14, prove invalid coordinates unreachable for the admitted producer or
preflight the entire payload before writing. Independently inject a transport
failure after a valid prefix. For T18, specify allowed partitions and the
sampling rule, then compare an independent oracle with both partitions.
Capture first divergence separately for logical actions, publication,
submitted bytes, safe reuse and physical visibility. Mark unavailable
observations unknown. Two runners sharing a projection formula can agree
while both miss an error.

### What the substitution check proves

Pin the GiftUI revision, Host implementation, reusable adapters, toolchain,
runtime profile, target constraints and rules for deriving limits. Within
those constraints regenerate each application's workload, exact limits,
backing and storage audit through documented inputs. Reject stale inputs
that understate the new workload before dependent work.
Report an application-specific exception separately and demonstrate common
fit where the comparison claims identical budgets. Use fresh sessions.

Record every changed source/build input. Passing requires no Core, Host-internal
or reusable-adapter modifications, no privileged package access, no copied
framework code and no dependency on the original application's bootstrap.
Portable presentation still imports only `GiftUI`. Verify each application's
own expected output/actions and the shared startup, failure, shutdown and resource
contracts; different applications need not produce identical pixels or actions.

The test targets application coupling, public API completeness and infrastructure
reuse. Record which existing features and boundaries the replacement exercises.
Success does not establish support for new features, arbitrary applications or
unexamined configurations. EI-003 can be verified with one application.

### Client setup and adapter replacement

For EI-003 and [I4-AC-003](../iterations/iteration-004-backend-and-application-integration.md#success-criteria-and-validation)
use the documented workflow on each Static target. Reuse the clean package,
Analyzer and recording adapter checks at their respective evidence levels.

1. **Application author.** From a clean checkout, add the public products,
   choose the target preset, supply the root view, state, workload bounds
   the preset cannot derive and required product bindings. Start the Host
   and drive the first ordinary frame through the documented execution path.
2. **Integrator.** Substitute the recording display in a fresh assembly.
   Identify the adapter, its dependencies, resource grants and configuration
   changes. Keep the portable UI and framework orchestration unchanged.
   Apply I4-AC-002's execution and compile/link requirements.
3. **Review the client work.** Record tools, prerequisites, generated inputs,
   generation steps and who maintains each required input. Fail the check
   if either path requires client wiring of framework internals, duplicated
   validation or runtime lifecycle logic, copied Analyzer bootstrap or
   handwritten framework offsets. A product may drive its own event loop.

Step and file counts are optional observations. Neither counts nor a
comparison with a previous implementation determine acceptance.

### Evidence matrix and discriminating checks

All checks below are **proposed validation**, not results of this editing pass.
The [evidence ledger](../reviews/rfc-013/README.md#evidence-ledger) records the
actual source/document inspection and historical result limitations.

| Host / configuration | Public integration evidence required | What current preparation does not prove |
| --- | --- | --- |
| macOS Native Application / Static | Clean package, native lifecycle, input, wake, first frame, failed start, stop and qualified finite zero-heap path | HardwareFreePresetRunner cannot establish native window integration or complete resource evidence |
| Linux Display / Raspberry Pi 1 ARMv6 Static | Actual Static ARMv6 build, framebuffer/input binding, external scheduler, allocation checks and teardown preserving shared resources | Existing Pi assembly and native rehearsal cannot qualify the new target path |
| Zephyr Generic Embedded / nRF52840-DK Static | Project Embedded build, exact board/wiring and bridge, bounded storage, callbacks and release; connected checks for DMA/physical timing | Source shape and cross-build cannot prove physical completion or strict whole-route allocation behavior |

For EI-008, a local versioned
package release rehearsal must include an actual successor performing checks
and a separately built client application selecting that release; metadata alone is insufficient.

The smallest lifecycle checks are RP-03/04 from discovery §24.17: fail after
each session acquisition/registration, preserve the primary error, retire only
owned effects, then exercise the second peripheral client. RP-01 checks supplied
backing; RP-08 rejects sufficient-looking but unsuitable/undersized capacity;
RP-09 audits construction, bridge, operation and teardown allocation behavior.
Compare a GiftUI bridge that allocates a temporary tile with a driver that
allocates private storage after a valid copy. The former violates GiftUI's
guarantee. The latter rules out a whole-route zero-heap claim. Check the
applicable target limits in both cases.
Select applicable existing fixtures before commissioning new bounded probes.

A logical replay controls time, input and completion and compares state,
ordered operations, encoded regions and release events at named boundaries.
It does not certify visible output, DMA timing, interrupt latency or opaque
driver costs. A future Hardware Validation Lab may pressure-test a continuously
consumed buffer or transfer-complete-but-display-busy endpoint; these are design
predictions, not added supported devices or a requirement to build the lab.

## Risks

- A completion races with teardown. Delay completion and assert the lifetime of storage, callback context and borrowed hardware through quiescence.
- A public preset exposes internal generic types or hides generated setup. Audit imports and build the independent package with documented inputs only.
- Off-board tests can hide physical transfer faults. Label logical observations and exercise the corresponding hardware path separately.
- A smaller buffer satisfies the RAM budget but misses the refresh deadline. Verify partial submission support and record throughput as an optimization question.
- A dependency update invalidates evidence while retaining a familiar preset name. Record the exact configuration and rerun affected checks.

## Open Questions

This is the canonical register. “Approval blocker” concerns this RFC's design,
not permission to run implementation. Evidence gates may remain after RFC
approval only when the selected architecture does not depend on their answer.
The [November answers](../reviews/rfc-013/answers-and-companion-amendments.md)
and [subsequent lifecycle review](../reviews/rfc-013/checkpoint-6/lifecycle.md)
record maintainer direction separately from owner review, implementation evidence and
formal RFC approval. Simulated outcomes do not close evidence gates.

| ID and exact question | Why / affected outcome | Options and current evidence | Missing evidence or deciding authority | Next discriminating action | Disposition |
| --- | --- | --- | --- | --- | --- |
| Q01 — What execution and failure contract bounds an opportunity and retires callbacks? | EI-004/005 | [Q01.1](#frame-failures-and-containment) applies ordinary frame rules and mandatory containment. [Q01.2](#initial-state-and-observation) keeps the model with the client and commits UI observation at publication. [Q01.3](#direct-frame-offer) carries transfer evidence in the synchronous offer result. | Review first-seal delivery, normalization under SPEC-009/013/014, [Q01.4](#failure-case-disposition-for-public-review) owner retention and [policy migration](#product-response-after-return), and [F-04/F-05 migration](#client-errors-at-integration-boundaries). | Contrast busy, counted refusal, partial mutation and failure after acceptance with diagnostics off. | **Q01.1–4 and [UI scheduling authority](#ui-scheduling-authority) settled for the draft.** [Notification and service](#scheduler-notification), [consumer timing](#clock-dependencies) and [client error ownership](#client-errors-at-integration-boundaries) settled. [Product response C](#product-response-after-return) selected. Exact types and owner mappings remain open. |
| Q02 — Which uncancellable operations satisfy synchronous teardown? | EI-004/006/007 | [Synchronous start](#startup-authority-and-service) returns activation failure after cleanup. Host closes ordinary admission on terminal fault and completes shutdown through service. Retire all accesses synchronously or prove independent ownership. | Verify [platform delivery](#shutdown-delivery), last access and [safe public rejection](#public-lifecycle-entry). Two-phase retirement needs separate review. | Inject partial registration, idle fault, competing stop and late DMA. Check presentation authority after storage reuse. | **Q02 direction settled for the draft.** The product holds [stop intent during startup](#stop-intent-during-startup). Platform integration delivers service. Owner review and Q06 adapter qualification remain due. |
| Q03 — What public assembly/bindings serve independent client applications and integration authors? | EI-001/002/003/006/007 | Client assembles all application dependencies. Frontend exposes declarative state, observation and actions. Platform Execution remains independent of Input and requires no session clock. [Working direction](#opportunity-and-device-progress) assigns device progress to participants and platform integration. A combined plan is optional in the runner. Assembly Validation checks compatibility before the factory supplies Host Core with verified bindings. | RFC-002/003 draft amendments; review the ADR-038/SPEC-015 migration and minimum public access | Separately built client application uses a preset, substitutes input, reaches the same screen action via standard wake and binds exact resources; review every changed construction edge | **[Composition](#q03-composition-decision), [participant access](#participant-access-after-assembly), [public assembly](#public-assembly-operation), [construction dependencies](#construction-dependencies) and [modeled eligibility](#deterministic-replay-across-bindings) settled for the draft.** Export review, contract migration, Static access checks and running consumer proof remain open. No ADR or Spec change. |
| Q04 — How are stack capabilities and UI requirements kept separate? | EI-006 and Host publication | Bounded setup outcomes, single GiftUICapabilities resolver, facts acquired outside pure validation, immutable Host snapshot and per-use choices fixed at assembly and checked at admission | RFC-006 and RFC-002 placement amendment review; exact minimal scrolling vocabulary/representation remains open | Fixed region-only configuration with distinct requirement sets. Reject A+B+C, report redraw and run B+C within budget, run C alone. Verify probe cleanup | **[Selection and validation](../reviews/rfc-013/q04/README.md#четыре-решения-для-rfc), fixed choices and [declaration ownership](#ui-requirements-and-conditional-use) settled for the draft.** Joint validation remains required. Automatic combination search is deferred to FW-007. [Root view and application navigation](#root-view-and-navigation) settled. Stack-owned selection without client runtime queries settled. [Unmet needs block activation and permitted substitutions are reported](#declared-needs-and-setup-outcomes). Tool inspection and notice delivery are deferred to FW-069. Owner review remains open. No global scrollMode or module re-export |
| Q05 — What rules govern support claims, and who makes actual commitments? | EI-005/006/008 | [Generic Reference Integrations and minimum commitments](#support-claims-and-responsibilities). Configuration owner handles integration reports and verification. Release owner publishes scoped claims and changes. | Named assignments, supported variants and evidence remain release decisions. I4 expansion needs explicit scope approval. | For a future claim, review the covered overrides, reporting route and successor release rehearsal. | **Design direction answered.** [Minimal composition](#composition-inputs-and-effective-configuration) and six conditional commitments. No current support declaration. FW-058 and FW-059 defer organizational work. |
| Q06 — What evidence qualifies each borrowed/foreign route and strict Static resource guarantee? | EI-004/007 and I4-06 | [Trust the declared contract](#supplier-trust-boundary), check [mandatory reserves](#mandatory-reservations-before-activation), scope [zero heap to GiftUI](#static-allocation-boundary) and apply [one set of startup rules](#required-facts-for-startup-and-resource-use). | Review ownership, last access and actual build evidence for selected participants. | RP-01/03/04/08/09 and review of the proposed owner contracts. | **Q06.1–4 direction settled for this draft.** [Q06.4](../reviews/rfc-013/q06/README.md#q064--применимость-результатов-проверок) follows Q05. Route feasibility remains open. |
| Q07 — What must an application author or integrator do to set up a Host? | EI-003 and I4-AC-003 | [Option C](#q07-setup-criterion-amendment--2026-12-27) assesses client responsibilities directly. | Reproducible instructions, prerequisites, generated inputs and client duties on each target. | Exercise [preset setup and display substitution](#client-setup-and-adapter-replacement). | **Criterion settled.** Integration evidence remains due in I4. |
| Q08 — Is later Proposal acceptance verified? | EI-001–008 and resources | The 28 November acceptance and 27 December matrix amendment supersede the earlier work plan | No missing authority for this Proposal revision | Preserve accepted component ceilings separately from deferred new consumer ceilings | **Closed**, [latest scope approval](../iterations/iteration-003-review/proposal-007-acceptance.md#revision-acceptance--2026-12-27) |

### Owner decisions needed before approval

| Register | Proposed resolution to review | Distinguishing evidence or judgement |
| --- | --- | --- |
| Q01 | Verify [Q01.2](#initial-state-and-observation) delivery and [scheduler authority](#ui-scheduling-authority) across the first seal. Check Analyzer timing at integration. Map [Q01.1](#frame-failures-and-containment) to the existing owner restrictions. Reconcile [Q01.3 normalization](#direct-frame-offer) and verify the result size. Verify Q01.4 preserves the first cause, the exact owner error and one safe disposition for combined faults. Check [client errors and partial mutation](#client-errors-at-integration-boundaries) independently of GiftUI admission failures. Verify [external product response](#product-response-after-return) without a policy callback. Verify shutdown preempts the frame wait. Verify [consumer handling of clock and timing failures](#clock-dependencies) under the existing disposition rules. | SPEC-001/009/010/013/014/015 owners check initial state, active-only execution, first routing, false acceptance and both error orders. RFC-005 checks F-01–06 without diagnostics. |
| Q02 | Confirm [service delivery](#opportunity-and-device-progress), [controlled startup](#startup-authority-and-service) and [cleanup-only access](#failed-start-cleanup-ownership-and-failure-delivery). Check [stop after return](#stop-intent-during-startup) on both activation paths. Verify [rejection before owner entry](#public-lifecycle-entry) and [retention without service](#shutdown-delivery). | SPEC-015 and ADR-038/039 review authority and lifetime. Qualify actual adapters under Q06, including queued callbacks and blocked executors. |
| Q03 | Specify the minimal work and outcome contracts for the selected [Frontend subsystem](#frontend-subsystem). Keep domain roles outside the reusable interface. Define Swift representations for the selected [Platform Execution Binding](#opportunity-and-device-progress) and verify [progress and exclusive access](#inter-frame-progress-checks) with and without Input. Verify the [internal handoff](#public-assembly-operation) against stale reports, changed grants and mismatched external interfaces. Review scoped access, UI workload, input and assets. Reconcile [test-target eligibility](#deterministic-replay-across-bindings) with ADR-033 and SPEC-009/011/014/015. | Review public access under RFC-002/003 and actual factory inputs under ADR-038. Replace graph-specific precedence fixtures only after owner approval. Demonstrate that equal reports cannot redirect work and stale contacts cannot activate a new binding. |
| Q04 | Review bounded setup outcomes under [the declaration model](#ui-requirements-and-conditional-use) against the selected [endpoint handoff](#independent-endpoint-validation), safe optional probe exclusion and [ordered alternatives](rfc-006-capability-system-architecture.md#q04-composing-requirements). | Reconcile [mixed failure precedence](rfc-006-capability-system-architecture.md#q04-mixed-failure-precedence) with SPEC-004. Verify one resolution, reject a changed projection or device and fail setup if redraw is the only remaining path and exceeds its budget. |

Q05 keeps release assignments downstream. Q06 can reopen feasibility.
Q07 requires direct evidence of the supported workflow on each target.
These checks do not confer architecture approval.

## Deferred and Follow-up Work

| Existing record | Disposition and revisit trigger |
| --- | --- |
| [FW-010](../future-work/fw-010-backend-transport-submission-retry.md) | Defer post-handoff recovery. Revisit for a specific stack when a reproducible fault prevents a required level of availability or input coherence. |
| [FW-013](../future-work/fw-013-fine-grained-failure-containment-recovery.md) | Revisit first-frame handling or coordinated recovery only when an ordinary frame rule fails a concrete requirement or measured recovery costs justify optimization. |
| [FW-065](../future-work/fw-065-secondary-frame-failures.md) | Revisit reporting multiple failures per offer when a reproducible case shows the missing cause impedes diagnosis or a permitted client decision. |
| [FW-069](../future-work/fw-069-capability-inspection.md) | Develop inspection with the first consuming tool. Revisit notice delivery with the first supported component needing it. Retain setup outcomes. |
| [FW-068](../future-work/fw-068-raster-operation-coverage.md) | Keep all five operations. Revisit if an unused operation alone excludes a concrete adapter or causes a measured Static budget failure. |
| [FW-067](../future-work/fw-067-cooperative-startup-cancellation.md) | Revisit cooperative cancellation if completing activation violates a measured time or energy budget, a product must prevent later effects, or activation becomes resumable. |
| [FW-066](../future-work/fw-066-asynchronous-host-startup.md) | Revisit a separate request if dispatch to the owner cannot deliver startup, or resumable activation if an unavoidable dependency needs that same executor during activation. |
| [FW-052](../future-work/fw-052-configuration-and-resource-advice.md) | Search across configurations and suggest changes to a developer. Revisit when a reproducible rejection has a known working alternative that developers struggle to discover. |
| [FW-053](../future-work/fw-053-inspectable-component-settings.md) | Inspectable. Revisit when QA or a tool needs to explain a difference that owner reports and build provenance cannot localize. |
| [FW-054](../future-work/fw-054-configurable-component-settings.md) | Configurable. Revisit when a tool needs to vary permitted settings across providers and whole variants or typed overrides prove insufficient. |
| [FW-055](../future-work/fw-055-configuration-identity-and-correlation.md) | Revisit configuration identity when QA or support cannot reliably match a detached result to its assembly using existing build and test records. |
| [FW-056](../future-work/fw-056-reusable-composition-inputs.md) | Revisit portable inputs, shared derivation or detailed provenance for a concrete consumer. Consider retaining checked inputs across calls only if inspection or delayed activation cannot meet a demonstrated need. |
| [FW-057](../future-work/fw-057-automated-evidence-review.md) | Revisit automated evidence review when repeated changes expose missed checks or measurable retest costs. |
| [FW-058](../future-work/fw-058-integration-support-guide.md) | Document support responsibilities when preparing the first public support claim or handing an integration to an independent maintainer. |
| [FW-059](../future-work/fw-059-support-models-and-commitments.md) | Revisit support models and service commitments when a maintainer can cover a named integration, independent packages need coordination or a release needs stronger guarantees. |
| [FW-060](../future-work/fw-060-reusable-component-verification.md) | Revisit shared verification tools when independent adapters need the same check or a demonstrated failure escapes the available controls. |
| [FW-061](../future-work/fw-061-preset-storage-overrides.md) | Revisit public storage overrides when changing one source requires copying a preset or a binding cannot support a needed refusal test. Concrete loans remain in scope. |
| [FW-062](../future-work/fw-062-bounded-runtime-allocation.md) | Revisit allocation policies on measured demand. Any policy requiring heap depends on separate approval of a compatible profile. |
| [FW-063](../future-work/fw-063-additional-runtime-profile.md) | Revisit only when a named workload or required integration demonstrates a limitation of Static and a meaningful alternative. |
| [FW-064](../future-work/fw-064-external-allocation-guarantees.md) | Revisit external allocation contracts and checks when a product needs a stronger guarantee or an observed allocation exposes a concrete gap. |
| [EXP-003](../explorations/exp-003-runtime-profiles-and-allocation.md) | Concluded. Revisit shared execution and storage choices if a real workload exceeds feasible startup reserves or a profile change requires target comparisons. |
| [FW-006](../future-work/fw-006-generated-target-configuration.md) | Revisit generation for repeated composition or UI workload drift, or measured specialization benefits. Consider optional dependency analysis when a concrete tool needs it or recurring defects escape direct checks. |
| [FW-007](../future-work/fw-007-cost-aware-capability-planning.md#competing-uses-at-assembly) | Revisit automatic joint choice when independent selections block a supported workload despite a demonstrated feasible fixed combination on the target. |
| [FW-051](../future-work/fw-051-component-reselection.md) | Revisit component reselection only when a required application scenario on a concrete target cannot fit a fixed assignment. |
| [SPIKE-076](../spikes/spike-076-static-requirement-discovery.md) | Completed type and branch probes. Recheck before selecting a public discovery hook, changing branch allocation or claiming Embedded cost bounds. |
| [FW-048](../future-work/fw-048-frontend-semantic-extensions.md) | Extend the standard Frontend when a platform team demonstrates missing UI semantics that existing composition and equivalent Backend work cannot express. |
| [FW-049](../future-work/fw-049-replaceable-frontend.md) | Revisit replacement at assembly when a second Frontend needs to reuse the stack and a translation or local extension cannot preserve its behavior. |
| [FW-050](../future-work/fw-050-provider-defined-capability-families.md) | Revisit provider-defined families when an actual operation and consumer need a guarantee beyond GiftUI-defined contributions. |
| FW-016, FW-030 | Distribution topology and integration experience feed this RFC. Revisit broader packaging once clean-consumer results justify additional products. The minimal public consumption path stays in scope. |
| EXP-002, SPIKE-014 | Existing preparation and external-access baseline. Refresh applicable evidence when source, visibility, toolchain or configuration changes. |
| SPIKE-068 | Retain the transfer-bound finding as candidate-specific evidence. Revisit its applicability when a materially different transfer strategy or a verified target configuration is available. |
| [FW-047](../future-work/fw-047-independent-host-and-application-lifetimes.md) | Independent application attachment and replacement within a live Host. Revisit when a concrete consumer needs to preserve the same session across roots. |
| FW-035 | Generated frontends concern application authoring. Revisit if a concrete alternative frontend requires a generated graph. |
| FW-038 | Revisit validation cost if a retained consumer exhibits a measured bottleneck. |
| FW-041 | [Client error ownership](#client-errors-at-integration-boundaries) is settled for the draft. Owner mappings and migration evidence still block adoption of dependent public interfaces. |

Registry operation, third-party certification and separate release pipelines remain excluded product choices; no such delivery is proposed. Existing deferred records below preserve the concrete simulator, resource and migration questions.

### Simulator, resource accountability and migration

[FW-022](../future-work/fw-022-contract-accurate-embedded-target-simulator.md)
owns simulator fidelity and prospective tooling; revisit when a concrete
preview/replay workflow needs a fidelity assessment. Deterministic Test Host
seams are current design; a board simulator, IDE integration and Hardware
Validation Lab product are not new commitments.

[FW-044](../future-work/fw-044-resource-accountability-development-loop.md)
owns generalized attribution/measurement and optimization; revisit with a
representative workload, matched controls and instrumentation. Declared
reservations, unknowns and inherited owner limits remain current obligations.

[FW-045](../future-work/fw-045-frontend-neutral-migration-platform.md)
owns full dual-stack orchestration and migration tooling. Revisit when a
product needs shared-surface handover between tiles or an adapter must
emulate another UI framework's deferred command replay. The present shared-peripheral second-client check
needs no second graphics framework. These records retain independent scope;
Q01–Q06 cannot be moved to them to make this RFC appear approvable.

## Decision Summary

All entries below are **candidate ADRs**, without assigned IDs or acceptance.

| Candidate | Alternatives / consequence | Affected contract owners after human acceptance |
| --- | --- | --- |
| Composition and public extension | Client-owned application composition. Shared typed UI assembly with independent Frontend and Backend subsystems and scoped bindings versus a minimal wrapper or fixed pipeline. Express dependencies through concrete construction. Review public access and replacement of the fixed graph checks | SPEC-002 dependency/public topology; SPEC-015 construction/validation; SPEC-005 asset binding/public access; SPEC-009/011 pointer provenance and ADR-033 test eligibility, SPEC-014 external adapter access, ADR-038 graph and the I4-06 contract review |
| Session execution and retirement | Explicit synchronous `start()` without product cancellation, one notification for UI or shutdown, platform-owned delivery, consumer-specific timing, externally scheduled UI steps including the first, participant and platform progress between frames, safe rejection of nested calls, direct one-shot offer and Host-driven shutdown through service. Synchronous retirement covers failed start. A two-phase alternative needs separate review. No finite stall guarantee | SPEC-009 opportunities/admission/handoff, SPEC-015 lifecycle, SPEC-014 post-transfer result and payload lifetime, SPEC-003 failures, SPEC-010/011/013 registration/action/runtime retirement |
| Effective capabilities and setup outcomes | Independent endpoint constraints versus a restricted expected value. Resolve once. Report permitted fallback and reject unmet needs before activation | SPEC-004 resolver vocabulary/results; SPEC-015 probe/publication and access; SPEC-002 portable imports |
| Static integration and reservation evidence | One Static runtime serves three targets. Presets arrange mandatory reserves before activation through owner-specific bindings. Retain build provenance and bounded execution facts without mandatory runtime metadata. Keep support claims separate from technical compatibility. | ADR-006/026 profile obligations and SPEC-001/002 target matrix, SPEC-015 assembly report and resource provenance; SPEC-013 storage audit; SPEC-014 payload capacity/lifetime; no new numerical consumer ceilings |

Capabilities and resource/support metadata can change independently, so the
third original extraction cluster is provisionally split. No new subsystem
owner replaces an existing semantic owner. RFC approval permits extraction;
human ADR acceptance precedes detailed Spec amendments and implementation.
See the [current companion disposition](../reviews/rfc-013/answers-and-companion-amendments.md#companion-scope)
for consumed guarantees and explicit amendment routes.

## References

- [CP6 independent review and decision record](../reviews/rfc-013/checkpoint-6/README.md)
- [CP5 review and requirement index](../reviews/rfc-013/checkpoint-5/README.md) and [CP4 cases](../reviews/rfc-013/checkpoint-4/stress-tests.md)
- [Host validation and teardown](../specs/spec-015-host-configuration.md), [Execution](../specs/spec-009-execution-cycle-and-frame-handoff.md) and [Backend](../specs/spec-014-backend-integration.md)
- [Accepted PROPOSAL-007](../proposals/proposal-007-external-application-integration.md)
- [Local role and sensitivity research](../discovery/giftui-host-architecture-working-paper-v17.md#11-role-coverage-and-observable-outcomes) (non-authoritative)
- [Review evidence, checkpoints and maintainer handoff](../reviews/rfc-013/README.md)
- [Runtime-derived records and scoped model access](rfc-014-runtime-derived-records-and-scoped-model-access.md)
- [External consumer access baseline](../spikes/spike-014-external-consumer-access-baseline.md) and [candidate transfer bound](../spikes/spike-068-candidate-transfer-bound.md)
