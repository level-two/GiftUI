---
id: RFC-013
feature: external-application-integration
title: External Application and Backend Integration
status: draft
authors:
  - codex
created: 2026-10-05
updated: 2026-11-29
proposal:
  - PROPOSAL-007
related_rfcs:
  - RFC-003
  - RFC-005
  - RFC-014
  - RFC-002
  - RFC-008
  - RFC-009
  - RFC-011
  - RFC-006
related_adrs:
  - ADR-006
  - ADR-007
  - ADR-008
  - ADR-010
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
  - SPEC-002
  - SPEC-004
  - SPEC-005
  - SPEC-009
  - SPEC-010
  - SPEC-011
  - SPEC-012
  - SPEC-013
  - SPEC-014
  - SPEC-015
related_future_work:
  - FW-016
  - FW-030
  - FW-035
  - FW-038
  - FW-041
  - FW-022
  - FW-044
  - FW-045
related_explorations:
  - EXP-002
related_spikes:
  - SPIKE-014
  - SPIKE-068
supersedes: []
superseded_by: []
target_milestone: ITERATION-004
---

# RFC-013: External Application and Backend Integration

## Summary

The configured Host gives application authors, board vendors and integrators a common place to assemble one UI stack. Its public contracts let each party supply the components it owns, determine what the resulting stack can do and verify that an update still serves its intended users. This draft proposes the integration boundaries and their observable behavior. The role scenarios below guide the choice of contracts and provide review cases for the resulting specifications.

## Context

[Accepted PROPOSAL-007](../proposals/proposal-007-external-application-integration.md) defines three starting points: a virtual display, known hardware with a maintained preset, and product firmware with existing drivers. The existing counter fixture has local Host and pipeline owners. Signal Analyzer has its own target Host and firmware wiring. Access to fixture internals does not demonstrate that a separately named package can build the same application.

Existing runtime, endpoint, session and raster machinery provide the extraction baseline. RFC-014 owns runtime-derived identity and scoped model access. Restricted P08 callback and ownership paths still require resolution or replacement and independent review before affected reuse. A new module boundary alone cannot establish their safety.

### Review baseline and authority — 2026-11-28

This revision uses clean `iteration-004-host` commit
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

The [discovery working paper](../discovery/giftui-host-architecture-working-paper.md)
is a question and alternative inventory at older baselines, not an owner
contract or demonstration of current behavior. Source observations, predictions,
validation still needed and maintainer choices are separated in the
[review evidence and handoff](../reviews/rfc-013/README.md).

## Scope and Decision Boundary

Review the Host from first screen through component substitution, target validation, release and maintenance. These activities share one architectural dependency: the configured assembly must identify its components, their responsibilities and the configuration for which a claim holds. Lifecycle and ownership are part of that contract. Shutdown during an outstanding transfer exercises one edge case of the porter's contract.

The Host consumes frame semantics from the runtime, scheduling services from the platform, and feature vocabulary and resolution rules from GiftUICapabilities. This RFC defines what the integrator supplies and observes at those boundaries. Resource owners expose the facts they already know. The infrastructure to collect measurements and define budgets belongs to subsequent resource-accountability and optimization work.

## Requirements

These obligations apply to client applications and integrations within the
supported contracts, profiles and validated resource limits. Host and integration
infrastructure must be reusable when the client application changes. Validation
therefore tests application substitution rather than requiring a particular
named example. EI identifiers retain traceability to the accepted Proposal;
its historical named cases remain source evidence, not the definition of this
substitution check.
Here, an **external client application** is built in a separately named package
using public products, without privileged package access, copied framework
sources or a dependency on reference-application bootstrap code.

| Proposal outcome | Architectural obligation | Required validation evidence |
| --- | --- | --- |
| EI-001 | Client applications build against public products without privileged package access or copied framework sources. Portable presentation imports only `GiftUI`; platform-specific assembly may import integration products. | Replace one client application with another using currently supported features and fitting the configured resource limits. Change only application-owned presentation, state, behavior and documented assembly inputs; build and run through public contracts without modifying Core, Host internals or reusable adapters. |
| EI-002 | Integration authors can replace the display-output adapter through public contracts while reusing the supported raster and session infrastructure. | Substitute an independently implemented adapter without modifying the application’s portable presentation, Host internals or raster/session implementation. Verify submitted output, failure handling and buffer-reuse timing against the selected adapter contract. |
| EI-003 | Application authors can assemble the supported stack with fewer manual setup steps and fewer application-maintained infrastructure files than the existing integration path. Required tools, generated files and generation steps are documented. | For each reference configuration, reproduce the existing path and the proposed path with equivalent application behavior, workload and toolchain. Count manual actions and maintained infrastructure files separately; both counts must decrease. List generated inputs and prerequisites so generation does not hide setup work. |
| EI-004 | Using the Host preserves the behavior defined by existing runtime and rendering contracts: view/model identity, state changes and action dispatch, layout and drawing order, frame cancellation, publication of committed state, transfer of presentation responsibility, typed failure results and resource lifetimes/limits. | Run the original and replacement applications on all four reference configurations. Check each application against its own expected output and actions, including failed startup, refused submission, frame abort and shutdown with a transfer in progress. Confirm the same lifecycle and resource guarantees without changing reusable framework assembly; application-owned bindings may differ. |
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

Three reference Hosts cover four configurations: macOS Native Application Host (Dynamic and Static), Linux Display Host (Raspberry Pi 1 ARMv6 Dynamic), and Zephyr Generic Embedded Host (nRF52840-DK Embedded Static). Static and Dynamic denote runtime behavior independently of library linkage. Keep Static operation finite and zero-heap. Preserve component ownership, typed failures and existing behavioral contracts. A target build needs the actual project toolchain. A support claim needs evidence for its named configuration.

## Proposed Design

### Design from the role requirements

The following scenarios explain what each person needs to accomplish and what
the proposed public contracts must make possible. They draw on the discovery
paper's [role requirements and cross-role scenarios](../discovery/giftui-host-architecture-working-paper.md#111-role-driven-design-and-traceability-matrix)
and [application integration scenarios](../discovery/giftui-host-architecture-working-paper.md#182-integration-scenarios-and-coverage).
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

### Assemble once at the application boundary

A generic integration supplies defaults for a first screen with a virtual display. A board preset selects the runtime, services, renderer, buffering and presentation, and documents its supported overrides. A custom assembly accepts the same responsibilities from product code. A product can start with a synchronous region writer. Introducing an asynchronous driver preserves view/state intent only when the selected payload ownership and retirement contract is satisfied; the existing borrowed tiled slot cannot escape (Q02).

The composition records board and display revision, component versions, toolchain and flags, runtime, peripheral wiring, variant and buffering. Components contribute capabilities and reservations. Resolve known facts and required probe results before activation; never amend an active effective snapshot (Q04). Expose these facts to client code, tooling and the Test Host. Bind test evidence, limitations and maintainer to the selected configuration. After an override or dependency update, compare the profiles and identify affected checks before extending a support claim.

### Common coordination and raster-specific composition

The recommended boundary coordinates a session through existing semantic
owners; it does not prescribe CPU pixel production as a universal Host stage.
The runtime retains state, actions, layout, frame and publication authority.
A presentation subsystem satisfies the one-shot endpoint contract and owns
its realization. For this delivery, that subsystem reuses the existing raster,
surface, session and display target machinery. Pixel layout, region writer,
stride and transport seams belong inside that raster family. This does not
promise a command backend or arbitrary component interchangeability.

The product composition root chooses a compatible runtime, presentation
subsystem, execution/input binding and resource provision. A preset chooses
these on its behalf and publishes permitted overrides. Host coordination
validates, activates and retires the delegated session; a preset is neither
a new runtime nor authority to initialize every supplied device. A concrete
Static composition may specialize these responsibilities without registries,
reflection, heap closures or one runtime object per box.

| Participant | Supplies/configures | Starts and replaces | Ownership constraint |
| --- | --- | --- | --- |
| Application/product | Portable view/model/action binding, workload, resources and session authority | Chooses preset or assembly; requests start/stop; rebuilds for replacement | Owns product navigation and lifecycle beyond the session |
| Preset/BSP | Defaults, wiring, allowed variants, shared-bus arbitration binding | Initializes only resources for which initialization authority is granted | Borrowing an initialized bus does not permit reset/deinitialization |
| Execution/input binding | Clock, normalized input, wake and serialized opportunities | Product loop or native runner drives it | Input routing authority is distinct from bus and display ownership |
| Presentation subsystem | Existing endpoint plus raster realization and admitted resource/configuration values | Composition chooses before activation | Consumes operations synchronously; only permitted lower-owned derived bytes survive |
| Display adapter/transport | Device protocol, region contract, completion and transport | Adapter vendor supports transport constraints; product injects implementation | Bus lease does not grant presentation authority; stop retires only session accesses |

A display substitution preserves portable source but requires reconciliation
of the new adapter's layout, lifetime, capabilities, resources and evidence.
A transport substitution keeps the same device adapter and source (EI-007),
but rechecks ordering, errors, byte layout and completion. A source-level
foreign bridge must state copy/borrow behavior, callback context, handle
ownership and failure conversion. No stable binary ABI is promised (Q03).

### Drive and retire a session

**Direction supplied by the maintainer; RFC acceptance pending.** Following
the attached answers, RFC-013 recommends retaining SPEC-015's synchronous,
idempotent ordered teardown. An adapter may integrate an uncancellable operation
if, before releasing affected Host resources, it establishes that every access
to them has completed. Work may continue after teardown only under independent
platform ownership, with no remaining path into the retired Host. Configurations
requiring asynchronous Host quiescence need a separately approved SPEC-015
amendment (Q02); they are not admitted by the recommended baseline.

| Transition | Recommended owner action | Lifetime, failure and release observation |
| --- | --- | --- |
| Configure / validate | Composition validates inert graph/resources with existing owner precedence before live construction | Failure produces no usable session; no hardware probe is hidden in pure validation |
| Attach / activate | Attach admitted borrowed services; record provisional acquisition ownership before foreign calls and finalize their disposition | Failure performs mandatory containment and synchronous rollback of acquired session effects; preserve original failure for product policy |
| Active / request work | Binding requests the authorized execution context through existing wake semantics | Callback records bounded signals; it never recursively runs update or mutates models |
| Active / update | One serialized non-reentrant opportunity invokes existing runtime sequencing | Coalescible wakes differ from admitted facts; no accepted action is silently dropped; scheduler observes pending/deadline/failure |
| Submit | Raster owner obeys selected SPEC-014 lifetime/handoff | Refusal before transfer retains producer ownership; acceptance, backing release and visible presentation are distinct |
| Teardown / quiescing | Refuse new delivery; stop source observation; cancel pointer sequences and pending Host callbacks; finalize active cycle and retire routing/model registration | Keep needed completion servicing available; wait for all direct/transitive accesses to Host-owned and Host-borrowed backing/context, or prove independently owned work retains no such access before proceeding |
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

The execution binding has a bounded pending-completion mechanism and explicit
overflow/failure behavior. It retains **exactly one SPEC-009 canonical wake
reason set and outstanding bit**, under ADR-038/SPEC-015. Driver completion
records do not create another runtime admission or scheduler authority. Preserve
fact timing, coalescing, pacing, deadlines and non-reentry. Exact public outcome
and work bounds stay Q01; no arbitrary driver wall-clock bound is promised.

### Failed-start cleanup ownership and failure delivery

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
failure through existing total policy to the product only after no pending or
in-progress callback can access released Host state. A driver registration that
cannot be synchronously detached or drained in the calling context is inadmissible
for this path. Independently owned platform work may continue only under the
same no-access-to-Host-or-session-loans proof as normal teardown; borrowed service usability and
presentation authority are checked separately.

The alternative two-phase extension would need to return the primary failure
**and** a bounded, lifetime-dependent cleanup obligation to the product, retain
partial session/backing until completion, identify who drives progress, and
prevent reuse before release. A dropped handle, timeout or generation check
would not establish retirement. This remains a separate Q02 amendment option,
not the recommended lifecycle and not a quietly added public return type.

Framework owners complete mandatory containment and partial-mutation,
publication and handoff finalization before residual product policy observes
the outcome. The product should not interpret internal owner catalogues.
Client business failures remain application state/recovery. Existing exact
rejection and execution-context transport remains until an owner amendment
proves preservation. [FW-041 F-01–06](../future-work/fw-041-framework-client-failure-boundary.md#current-architecture-and-contract-review)
all apply to extraction: F-01/02 classify/normalize at framework owners; F-03
separates mandatory effects from product choices; F-04 keeps business representation
client-owned; F-05 preserves exact partial-mutation outcomes; F-06 scopes public
lifecycle policy on both profiles. Q01 owns the unsettled public mapping.

### Failure-case disposition for public review

The maintainer answers request this F-01–06 map. These are representative
phase-specific cases within the [FW-041 findings](../future-work/fw-041-framework-client-failure-boundary.md),
not a six-case replacement error enum. The table remains open for owner review
(Q01). Public outcomes preserve activation/cycle stage, actual mutation,
publication, accepted handoff, containment and valid next actions. Exact causes
may also be diagnostic; correctness-relevant rejection and execution context
remain authoritative bounded outcomes under the current contracts.

| Finding / case | Owning contract | Mutation already performed | Publication | Handoff | Permitted next action |
| --- | --- | --- | --- | --- | --- |
| F-01a initial root/candidate failure | Detecting owner, SPEC-013 pipeline, SPEC-015 Activation | Preserve actual progress, no assumed rollback | No prior complete root; discard partial candidate | None for failed initial candidate | Failed activation, synchronous cleanup, return original finite failure; next attempt constructs fresh Host |
| F-01b active candidate failure with owner-permitted containment | SPEC-010/013 owner, SPEC-015 containedCandidateFailure | Applied effects remain applied/dirty as required | Discard candidate; preserve prior complete publication | None for candidate | Allowed continueOperation or quiesceAffectedScope; current preset selects continue. Invariant/identity exhaustion is not automatically containable |
| F-02a semantic/layout/drawing failure before publication | Focused owner/adapter, SPEC-009/013 finalization | Preserve already-dirty state; actual new mutation may add dirty intent | No new publication; release candidate/workspace once | None | Preserve exact failure/context and complete mandatory finalization; no automatic action replay; no-root routes to activation failure |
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

### Replaceable input and application resource bindings

The product supplies a replaceable pointer observation adapter. The platform
binding normalizes coordinates/contact phases into existing GiftUI values;
the target-local gate associates the observation with the eligible physical
presentation revision at observation time. Unknown/stale/unavailable eligibility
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
in-repository fixture. A product integrator controls stop but a porter controls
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
| GiftUI and runtime | Portable declarations, state/action and frame semantics | Portable views depend only on GiftUI. |
| Host composition | Select and validate components, drive lifecycle, expose the configured stack | Depends on component contracts. Core has no dependency on board presets. |
| Platform services and BSP | Clock, input, scheduler wakeup, board wiring and shared peripheral access | Existing firmware may supply services and retain hardware authority. |
| Renderer, surface and buffering | Produce agreed pixels and identify storage owner, limits and reuse rules | Consume render operations and presentation constraints. |
| Presentation adapter and transport | Submit regions and report failure, completion and release | The adapter takes its transport from composition and remains reusable across boards. |
| GiftUICapabilities | Resolve contributions and requirements | Hosts and tools consume a shared vocabulary and resolution behavior. |
| Presets and Test Host | Supply production defaults or deterministic substitutes | Assemble lower-level modules through the public integration path. |

## Support Claims and Responsibilities

The RFC establishes claim rules, not a declaration that a particular variant
is supported. Each claim names preset/revision, runtime profile, relevant
component and hardware revisions, workload, performed checks, limitations and
responsible owners. Distinguish configuration identity from unit/session probe
observations. An override carries forward only evidence whose assumptions still
hold; rerun affected checks before extending the claim.

The **configuration owner** maintains reproducibility, reruns affected checks
and investigates regressions. The **release owner** decides whether to publish
the claim. One person may hold both roles, but neither a component's local
conformance nor a passing desktop test establishes whole-stack device support.
Named people, supported variants and actual publication remain downstream
release decisions requiring evidence, not RFC architectural approval blockers.
Three reference Hosts/four configurations remain the design-validation boundary;
a lab experiment adds no supported port. I4 delivery expansion requires an
explicit scope decision. Q05 records this separation.

## Public API Impact

Expose a supported construction path for a preset and public extension contracts for custom components. The author selects the Host at the entry point and supplies views, services, resources and explicit overrides. Candidate operations are equivalent to start, request work, bounded update and stop; Q01–Q03 govern their owner amendments and public shape. A caller must be able to observe finished shutdown. A preset documents its actual assembly and available overrides.

Use direct conformance for existing components when semantics match. A thin language bridge can translate a borrowed driver handle, region, layout, storage and completion context. Document whether the bridge copies or borrows storage and who supplies it. A C-compatible source adapter is a candidate. A stable binary ABI requires a demonstrated independent binary consumer. Exact visibility, Swift types, error representation and product split remain under review.

## Capabilities Impact

Use the single `GiftUICapabilities` resolver; components contribute evidence,
not independently authoritative application feature flags. Structural/resource
validation precedes publication. Existing ADR-017/019 and SPEC-004 require one
immutable effective snapshot before the first run cycle; operational health
changes do not renegotiate it. A changed component, policy, extent or resource
configuration requires fresh validation and a fresh Host. Selecting a different
admitted screen against the same effective snapshot does not change that stack.

Probe-dependent facts remain unresolved **before activation**. No partially
usable snapshot reaches an active runtime. The recommended candidate is a
separate, explicitly fallible probe/attachment phase that establishes required
facts, followed by existing pure resolution and reconciliation before admitting
work. This requires review against SPEC-015 construction order (Q04); it must
not introduce side effects into its pure validator. Missing mandatory stack capability prevents Host activation. Proposed
per-screen requirements are evaluated against the frozen result before that
screen/workload is activated: unavailable required behavior produces a screen diagnostic;
optional behavior permits an explicit valid fallback selected before workload
activation. The published choice is immutable for that active workload. All admitted screens and
fallbacks must fit the prevalidated workload/resource envelope. A run-time device
fault goes to health/failure handling, not mutation of the snapshot.

The scroll-controller example is a **proposed vocabulary exercise**. A controller
may support scroll while its region-write adapter cannot expose it; a screen
requiring hardware scroll cannot be admitted on that basis. A redraw fallback
has different costs and must be chosen explicitly before workload activation. SPEC-004 currently has a
closed raster-presentation vocabulary, and portable `GiftUI` does not re-export
`GiftUICapabilities`. Screen-level declaration/public exposure therefore needs
RFC-006/ADR-018–020/SPEC-004 owner amendment (Q04), not a new flag inserted by
this RFC. An independent screen continues on the **same Host**, as required by the
accepted Proposal. Screen admission reads the same immutable snapshot; it does
not rerun resolution or change the graph. Q04 must specify this distinction
from the existing required raster family startup gate. A screen outside the
prevalidated envelope needs a new composition, not a hidden capacity increase.

Check the first-screen case as well: rejection of screen A's requirements occurs
before its workload is admitted and is not an attempted initial-root derivation.
B can still be selected for the same configured Host, with activation performed
once after valid selection. If an admitted initial root actually fails during
activation, SPEC-015's failed-activation cleanup/fresh-Host rule applies instead;
never call activate again on that failed instance.

For each result expose the requirement, effective supported behavior, limiting
component and configuration identity. Separate declared configuration,
probe observation, selected policy, operational health and evidence of support.
Host and tools use identical resolver inputs/results. The façade supplies
portable typed requirements/read-only results without re-exporting
GiftUICapabilities; the separate capability-owner amendment defines resolution
for required hardware scrolling and explicitly permitted redraw. Q04 retains
this recommendation pending maintainer and owner approval. A Static device needs
the bounded effective values and failure facts required for execution. Full
provenance, explanatory strings, dependency graph and evidence can be emitted
at build time, joined by configuration identity. Keep that reproducible identity separate
from observed target/unit identity, probe/session identity, time and evidence
revision: two units with identical configured pins may produce different probe
results. Expose the actual bounded observed result to execution and carry its
evidence lineage in the report/tool output. Probe-dependent values and
resource safety checks cannot be erased merely because metadata is off-device.

**Pass 3 thought experiment (prediction).** An indie developer replaces a
vendor preset's scrolling adapter with a conforming region-only adapter. The
vendor knows controller features; the developer knows the actual binding.
Publishing the union of declarations would falsely admit the screen although
both vendors honored their local contracts. Resolve only end-to-end exposed
behavior, invalidate affected evidence, and require Q04 vocabulary review.
A capability pass cannot certify memory fit when the new driver's cost is
unknown; QA replay and a commercial shipping decision need different evidence.

## Backend Impact

Keep rasterization and endpoint/session machinery reusable. The recording adapter and physical adapters consume the same region contract. The adapter states whether it copies or borrows pixels, its completion context, and what happens on refusal. Input and touch calibration remain with platform services. A display vendor can exercise one adapter against two transports. The board owner supplies hardware defaults and arbitration. Validate a multi-supplier configuration with both display and input on a shared bus.

## Static / Embedded Impact

Compose a bounded stack with explicit buffer capacities and backing lifetime. Specialization or generated bindings may be appropriate. List all generated and manual inputs. Keep dynamic discovery, heap allocation and an OS event loop optional for the integration as a whole and absent from the required Static path. Test construction, callbacks, wakeups, failures and shutdown with the Embedded compiler. Record executor or interrupt-context transitions and demonstrate that a queued completion cannot reference expired storage.

## Performance

Bounded progress matters to an application that shares its scheduler with the UI. Review whether an update can yield while presentation is pending and whether a completion can wake the scheduler. Trace-based tests can demonstrate these behaviors. Update duration, transfer throughput and bridge overhead are useful future measurements. Selecting benchmarks and setting numerical targets belongs to optimization work once workloads and instrumentation are available.

## Memory / Binary Size

Expose the owner, region, declared capacity and lifetime of storage where known. A borrowed reference identifies its originating reservation. An opaque driver may declare its private cost unknown. For example, a 240 × 320 tightly packed RGB565 frame occupies 150 KiB by construction. This is a property of that buffer configuration; whole-application RAM depends on additional reservations and lifetimes.

Preserve finite, zero-heap Static operation. The integration design must make explicit storage and lending possible. The accepted Proposal defers new numerical consumer ceilings until representative workloads, controls and instrumentation exist. This does not waive existing component or target limits in accepted ADRs/Specs (including SPEC-004), finite zero-heap execution, or resource safety. Automated attribution and new consumer budgets belong to resource-accountability work; unavailable measurements remain unknown.

Resource publication distinguishes requirement, provision and evidence. Each
reservation identifies origin, owner, aliases, required/supplied capacity,
alignment, memory/access domain, phase lifetime and release condition where
relevant. Count one allocation once; shared or overlaid storage requires a
proof of non-overlapping accesses, not equal pointer values or equal capacity.
Include bridge staging, callback records and activation/retirement overlap.
Driver-private cost may be unknown for generic bring-up; unknown allocation
behavior cannot establish strict Static zero-heap or target fit (Q06).

## Alternatives

| Choice                                             | Why consider it                                                                                                                           | Trade-off and discriminator                                                                                                                     |
| -------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| Preset factories or explicit typed assembly        | Factories simplify known boards. Explicit assembly fits product-owned firmware.                                                           | Compare both using the same application-substitution scenario and adapter. Prefer shared lifecycle machinery if it keeps setup smaller and supports component replacement. |
| Host runner or application-driven update           | A runner simplifies desktop integration. Firmware needs to retain scheduler authority.                                                    | Prototype a runner over bounded update. Verify responsiveness while transfers are pending.                                                      |
| Drain or confirmed cancellation                    | Draining supports existing drivers. Cancellation can shorten shutdown when hardware guarantees quiescence.                                | Test both with delayed callbacks and a borrowed bus, including a driver without cancellation.                                                   |
| Direct conformance, source bridge or versioned ABI | Direct conformance minimizes glue. A bridge accommodates an existing driver. A binary contract may help independently shipped components. | Exercise two integrations and record ownership, copies, allocation and deployment needs.                                                        |

Additional common-boundary alternatives:

| Candidate | Benefit | Cost and recommendation |
| --- | --- | --- |
| Minimal public wrapper over existing reference Hosts | Small extraction, less new design | May preserve application-specific assembly and cannot by itself establish independent replacement; retain it as the first control for EI-003 |
| Fixed universal raster pipeline | Simple reference implementation and predictable slots | Makes pixel storage mandatory even for a conforming non-raster endpoint; keep raster structure inside its subsystem |
| Arbitrary graph / runtime plugin registry | Broad runtime variability | Requires unbounded discovery, compatibility and lifetime machinery unnecessary for accepted cases; prefer bounded typed assembly plus presets |
| Semantic coordination with focused raster extension seams | Reuses owner algorithms while separating product authority | Requires explicit graph/access and retirement decisions; recommended candidate, subject to Q01–Q04 |

## Rejected Approaches

The prior candidate assessment recorded a no-go for its specific operation-major transfer strategy under the 4 MHz timing assumption. That disposition has limited applicability. The alternatives above have no documented review rejection for the proposed Host.

## Compatibility

Preserve portable imports and observable runtime behavior across profiles. Keep existing data, state and action interpretations and one-shot handoff behavior. Public API and binary stability guarantees for new integration interfaces remain open. A target profile records versions and the scope of its verification.

### Application migration and substitution

Classify existing integration code as reusable framework assembly,
application-owned behavior/bindings or instrumentation. Replace the client
application through the public boundary while keeping Core, Host internals and
reusable adapters unchanged. Document permitted assembly inputs; changing them
must not require handwritten framework storage offsets or copied bootstrap code.

Map prior evidence to reuse with justification, refresh or unmet. Resolve or
replace any restricted P08 route and qualify the actual public integration
before dependent adoption. Application substitution does not by itself establish
safety of that route. Historical migration records retain their named applications
and sequencing; they do not define the general substitution test.

## Testing Strategy

| Workload | Checks and evidence |
| --- | --- |
| Application substitution and external adapter integration (EI-001–003) | Build and run two independently named client applications through the same public integration on all four target configurations. The replacement changes presentation and behavior using existing supported features and configured resource limits. Audit the diff for application-only changes and documented assembly inputs. A recording adapter checks each application against its own expected state and pixels. Count setup actions/files against a matched control. |
| Lifecycle preservation across application substitution (EI-004) | Inject startup failure after partial acquisition, submission refusal, delayed completion, frame abort and stop during DMA. Check storage release, callback quiescence and subsequent use of the shared bus. Exercise external and platform-driven execution. Qualify both application entry points. |
| Usability and release reconstruction (EI-005–006) | Have another developer follow each guide, replay pause/resume with scripted input and test clock, capture at fixed logical times and locate the first device divergence. Apply a peripheral override and update one dependency. Compare profiles, capabilities, cost and support claims. |
| Transport reuse and handover (EI-007–008) | Send the same region via two transports using unchanged adapter and view sources. Record wiring, declared copy behavior and completion. Give an independent maintainer the package, release authority and checks. Have a separately built client application adopt the resulting version. A local release rehearsal is sufficient. |
| Configured Host obligations | Run the two-adapter capability fixture before and after probe; reject the required-scroll screen, admit optional redraw and continue an independent screen on the same Host. Test external pointer revision races/cancellation and mismatched application resource identities. Check a declared buffer size, a borrowed alias and an unknown driver reservation. Reproduce component versions and board revision from a clean checkout. |

Label results by source revision, compiler, flags and configuration. Record host rehearsal, target compilation and connected-device observations separately. Capture logical ordering under deterministic replay and label physical observations with their device configuration. These are planned checks. No qualifying runs for this revision are supplied.

### What the substitution check proves

Pin the GiftUI revision, Host implementation, reusable adapters, toolchain,
profile and resource limits. Build and run the original application, then a
replacement with different application-owned presentation/state/behavior using
only already supported features. Use fresh sessions and each application's
documented assembly inputs; this is not runtime hot-swapping.

Record every changed source/build input. Passing requires no Core, Host-internal
or reusable-adapter modifications, no privileged package access, no copied
framework code and no dependency on the original application's bootstrap.
Portable presentation still imports only `GiftUI`. Verify each application's
own expected output/actions and the shared startup, failure, shutdown and resource
contracts; different applications need not produce identical pixels or actions.

The test targets application coupling, public API completeness and infrastructure
reuse. Record which existing features and boundaries the replacement exercises.
Success does not establish support for new features, arbitrary applications or
unexamined configurations. Keep EI-003's equivalent candidate/control setup
comparison separate: different applications are not a matched performance or
setup-improvement control.

### Evidence matrix and discriminating checks

All checks below are **proposed validation**, not results of this editing pass.
The [evidence ledger](../reviews/rfc-013/README.md#evidence-ledger) records the
actual source/document inspection and historical result limitations.

| Host / configuration | Application-substitution evidence required | What current preparation does not prove |
| --- | --- | --- |
| macOS Native Application / Dynamic | Clean package plus native application lifecycle, input, wake, first frame, failed start and stop | Current executable enters HardwareFreePresetRunner; that does not prove native window integration |
| macOS Native Application / Static | Same behavior and native lifecycle with qualified finite zero-heap path | Native Static fixture is not Embedded compiler or complete resource evidence |
| Linux Display / Raspberry Pi 1 ARMv6 Dynamic | Actual ARMv6 build, framebuffer/input binding, external scheduler, teardown preserving shared resources | Host rehearsal is neither target compilation nor connected display evidence |
| Zephyr Generic Embedded / nRF52840-DK Static | Project Embedded build, exact board/wiring and bridge, bounded storage, callbacks and release; connected checks for DMA/physical timing | Source shape and cross-build cannot prove physical completion or strict whole-route allocation behavior |

For EI-003 reproduce an equivalent executable control per configuration with
the same workload, portable behavior, toolchain and target identity. Count
manual actions and user-maintained infrastructure files separately. Inventory
generated artifacts, generation steps and prerequisites. A blocked control
cannot support a numerical improvement claim. For EI-008, a local versioned
package release rehearsal must include an actual successor performing checks
and a separately built client application selecting that release; metadata alone is insufficient.

The smallest lifecycle checks are RP-03/04 from discovery §24.17: fail after
each session acquisition/registration, preserve the primary error, retire only
owned effects, then exercise the second peripheral client. RP-01 checks supplied
backing; RP-08 rejects sufficient-looking but unsuitable/undersized capacity;
RP-09 audits construction, bridge, operation and teardown allocation behavior.
Select applicable existing fixtures before commissioning new bounded probes.
Do not rerun stopped P08 experiments as part of this plan.

A logical replay controls time, input and completion and compares state,
ordered operations, encoded regions and release events at named boundaries.
It does not certify visible output, DMA timing, interrupt latency or opaque
driver costs. A future Hardware Validation Lab may pressure-test a continuously
consumed buffer or transfer-complete-but-display-busy endpoint; these are design
predictions, not added supported devices or a requirement to build the lab.

### P08 affected-path qualification

The [restricted reuse register](../iterations/iteration-003-review/p08-unmet-safety-closeout-disposition.md)
retains S1 foreign callback/callee, alias/lifetime/reentry questions; S2
Endpoint → Session/temporary Target → offer/render/emitter and
`Control.backend.write` identity/lifetime joins; and S3 `submitPayload`/nested
Stroke callback-owner joins. Frozen/unmet evidence and SO-09 remain unchanged.
Resolve or replace each actually adopted route, validate negative alias,
lifetime, failure/refusal and reentry cases, and obtain independent safety
review across applicable configurations. Moving it to a public module is no
qualification. Unrelated design work can proceed; Q06 tracks adoption.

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
The [maintainer answers](../reviews/rfc-013/answers-and-companion-amendments.md)
resolve direction separately from owner review, implementation evidence and
formal RFC approval. Simulated outcomes do not close evidence gates.

| ID and exact question | Why / affected outcome | Options and current evidence | Missing evidence or deciding authority | Next discriminating action | Disposition |
| --- | --- | --- | --- | --- | --- |
| Q01 — What execution and failure contract bounds an opportunity and retires callbacks? | EI-004/005 | Maintainer direction: one non-reentrant wake; bounded public outcomes preserving owner admission/rejection/containment/publication/handoff. F-01–06 case table now supplied above | Failure/Host owner review of exact public projection and F-04/F-05 client boundary, not a new generic retry policy | Review each table case, including no initial root, prior publication, partial mutation and accepted transfer; differential normalizer evidence later | **Direction answered; case-by-case mapping remains open for review** under RFC-005 amendment |
| Q02 — Which uncancellable operations satisfy synchronous teardown? | EI-004/006/007 | Maintainer direction: synchronous idempotent teardown; finish every Host-owned/borrowed access with progress possible while waiting, or retain fully independent platform ownership and sever all Host callback paths | Adapter-specific retirement proof; two-phase amendment only if a required route cannot satisfy either condition | Reuse Host backing then deliver old DMA/callback; include partial/failing registration and presentation authority | **Direction answered; adapter qualification open** in Q06. No two-phase API selected |
| Q03 — What public assembly/bindings serve independent client applications and integration authors? | EI-001/002/003/007 | Focused typed public assembly shared by preset and external integrator; source bridge, input/wake, exact SPEC-005 resource binding; names/signatures follow Spec | RFC-002/003 draft amendments; ADR-038 edge inventory and minimal export closure remain review work | Separately built client application uses a preset, substitutes input, reaches the same screen action via standard wake and binds exact resources; review every changed construction edge | **Direction answered; companion boundary/graph review open**; no ADR or Spec change |
| Q04 — How are stack capabilities and screen requirements kept separate? | EI-006 and Host publication | Bounded typed façade; single GiftUICapabilities resolver; facts acquired outside pure validation; immutable Host snapshot; owner-defined requirement/fallback evaluation independently before each screen workload starts | RFC-006 and RFC-002 placement amendment review; exact minimal scrolling vocabulary/representation remains open | Same region-only Host rejects required-scroll A, admits explicit-redraw B and independent C within validated capacities; test probe cleanup | **Direction answered; companion owner review open**. No global scrollMode or module re-export |
| Q05 — What rules govern support claims, and who makes actual commitments? | EI-005/006/008 | Named reproducible configurations/verified overrides and scoped evidence; configuration owner maintains checks, release owner publishes claim, possibly same person | Named assignments, supported variants and evidence remain release decisions; explicit I4 scope approval for expansion | Review override evidence applicability and successor release rehearsal | **Architecture direction answered**; individual support commitments are downstream, not RFC approval blockers |
| Q06 — What evidence qualifies each borrowed/foreign route and strict Static resource guarantee? | EI-004/007, resource and lifetime decisions | Explicit reservation ledger and unknowns; P08 S1–S3 restrictions remain; replace or resolve actual adopted path | Actual-path ownership, allocation/stack and target evidence plus independent safety review | RP-01/03/04/08/09 checks scoped to selected routes; no restart of stopped P08 campaigns | **Implementation/adoption blocker**; becomes RFC blocker if no feasible selected route is evidenced |
| Q07 — What executable matched control demonstrates setup reduction on each configuration? | EI-003 | Existing SPIKE-014 proves access gaps, not setup reduction. Compare existing reference assembly and candidate with same behavior/toolchain | Reproducible controls, action and maintained-file counts; generated inputs/prerequisites inventory | Reproduce controls on all four configurations before reporting improvement | **Downstream acceptance evidence gate**; no current improvement claim |
| Q08 — Is later Proposal acceptance verified? | EI-001–008 and resources | Accepted repository revision and explicit 28 November record supersede older local sketch and work-plan warning | No missing authority for this Proposal revision | Preserve accepted component ceilings separately from deferred new consumer ceilings | **Closed**, [acceptance record](../iterations/iteration-003-review/proposal-007-acceptance.md#revision-acceptance--2026-11-28) |

## Deferred and Follow-up Work

| Existing record | Disposition and revisit trigger |
| --- | --- |
| FW-016, FW-030 | Distribution topology and integration experience feed this RFC. Revisit broader packaging once clean-consumer results justify additional products. The minimal public consumption path stays in scope. |
| EXP-002, SPIKE-014 | Existing preparation and external-access baseline. Refresh applicable evidence when source, visibility, toolchain or configuration changes. |
| SPIKE-068 | Retain the transfer-bound finding as candidate-specific evidence. Revisit its applicability when a materially different transfer strategy or a verified target configuration is available. |
| FW-035 | Generated frontends concern application authoring. Revisit if an independent frontend needs the boundary. |
| FW-038 | Review shared fixture ownership at extraction. Retire duplicate orchestration only after equivalent coverage is demonstrated. |
| FW-041 | Public Host failure ownership is an **open blocker** above. Resolve it before adopting dependent public interfaces. |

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
owns full dual-stack orchestration and migration tooling; revisit for a concrete
shared-surface migration. The present shared-peripheral second-client check
needs no second graphics framework. These records retain independent scope;
Q01–Q06 cannot be moved to them to make this RFC appear approvable.

## Decision Summary

All entries below are **candidate ADRs**, without assigned IDs or acceptance.

| Candidate | Alternatives / consequence | Affected contract owners after human acceptance |
| --- | --- | --- |
| Composition and public extension | Semantic coordination plus bounded typed assembly/presets versus minimal wrapper or fixed pipeline; preserves product authority but needs public access and exact graph review | SPEC-002 dependency/public topology; SPEC-015 construction/validation; SPEC-005 asset binding/public access; SPEC-009/011 pointer provenance; SPEC-014 external adapter access; ADR-038 graph if changed |
| Session execution and retirement | Retain synchronous retirement with adapter-specific no-Host-access proof versus separately amended two-phase retirement; independent platform work may outlive Host only without access to retired state, no finite stall guarantee | SPEC-009 opportunities/admission/handoff; SPEC-015 lifecycle; SPEC-014 only if payload handoff changes; SPEC-003 failures; SPEC-010/011/013 registration/action/runtime retirement |
| Effective capability publication | Bounded typed façade and minimal owner vocabulary amendment versus integration-only exposure; immutable active snapshot remains | SPEC-004 resolver vocabulary/results; SPEC-015 probe/publication and access; SPEC-002 portable imports |
| Reservation and profile evidence publication | Build-time provenance plus bounded execution facts versus mandatory runtime metadata; exact configuration/support claims remain separate from technical compatibility | SPEC-015 assembly report and resource provenance; SPEC-013 storage audit; SPEC-014 payload capacity/lifetime; no new numerical consumer ceilings |

Capabilities and resource/support metadata can change independently, so the
third original extraction cluster is provisionally split. No new subsystem
owner replaces an existing semantic owner. RFC approval permits extraction;
human ADR acceptance precedes detailed Spec amendments and implementation.
See the [current companion disposition](../reviews/rfc-013/answers-and-companion-amendments.md#companion-scope)
for consumed guarantees and explicit amendment routes.

## References

- [Accepted PROPOSAL-007](../proposals/proposal-007-external-application-integration.md)
- [Local role and sensitivity research](../discovery/giftui-host-architecture-working-paper.md#11-role-coverage-and-observable-outcomes) (non-authoritative)
- [Review evidence, checkpoints and maintainer handoff](../reviews/rfc-013/README.md)
- [Runtime-derived records and scoped model access](rfc-014-runtime-derived-records-and-scoped-model-access.md)
- [Counter Host fixture](../../Tests/ContractFixtures/SPEC015/RuntimeDerived/CounterHostOwner.swift) and [pipeline fixture](../../Tests/ContractFixtures/SPEC015/RuntimeDerived/CounterPipelineOwner.swift)
- [External consumer access baseline](../spikes/spike-014-external-consumer-access-baseline.md) and [candidate transfer bound](../spikes/spike-068-candidate-transfer-bound.md)
