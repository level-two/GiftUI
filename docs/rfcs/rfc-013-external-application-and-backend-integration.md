---
id: RFC-013
feature: external-application-integration
title: External Application and Backend Integration
status: draft
authors:
  - codex
created: 2026-10-05
updated: 2026-11-23
proposal:
  - PROPOSAL-007
related_rfcs:
  - RFC-014
  - RFC-002
  - RFC-008
  - RFC-009
  - RFC-011
related_adrs:
  - ADR-006
  - ADR-007
  - ADR-008
  - ADR-010
  - ADR-025
  - ADR-026
  - ADR-033
related_specs:
  - SPEC-002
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

## Scope and Decision Boundary

Review the Host from first screen through component substitution, target validation, release and maintenance. These activities share one architectural dependency: the configured assembly must identify its components, their responsibilities and the configuration for which a claim holds. Lifecycle and ownership are part of that contract. Shutdown during an outstanding transfer exercises one edge case of the porter's contract.

The Host consumes frame semantics from the runtime, scheduling services from the platform, and feature vocabulary and resolution rules from GiftUICapabilities. This RFC defines what the integrator supplies and observes at those boundaries. Resource owners expose the facts they already know. The infrastructure to collect measurements and define budgets belongs to subsequent resource-accountability and optimization work.

## Requirements

| Proposal outcome | Architectural obligation |
| --- | --- |
| EI-001 | A clean external counter/status and Canvas consumer uses public products and imports only `GiftUI` in portable presentation. |
| EI-002 | An external recording adapter can replace presentation and reuse the existing raster/session path. |
| EI-003 | On each target, reduce both manual actions and maintained infrastructure files against a reproduced control. Count generated inputs and prerequisites. |
| EI-004 | Both applications use the Host on all four configurations, preserving state, actions, layout, operation order, abort, publication, handoff, failures and resource guarantees. |
| EI-005 | Application and adapter guides enable another developer to reproduce setup, customization, diagnostics, migration and support checks. |
| EI-006 | Compose a vendor preset and independent adapter, override a peripheral, replay off-board and revalidate after a dependency update. |
| EI-007 | Run the same device adapter and portable source on two injected transports. Verify pixel layout, completion and buffer release. |
| EI-008 | Transfer a versioned integration and release authority. A successor reproduces checks and a separate consumer adopts the update. |

Every configured Host must expose effective capabilities, a reproducible target profile and the ownership and reservation facts available from its components, including unknown costs. The application can outlive the UI and regain use of every borrowed resource after shutdown or failed startup.

## Constraints

Support macOS Dynamic, macOS Static, Raspberry Pi 1 ARMv6 Dynamic and nRF52840-DK Embedded Static. Static and Dynamic denote runtime behavior independently of library linkage. Keep Static operation finite and zero-heap. Preserve component ownership, typed failures and existing behavioral contracts. A target build needs the actual project toolchain. A support claim needs evidence for its named configuration.

## Proposed Design

### Design from the role requirements

Read each row as a review case. The identifiers refer to the four selected requirements for that role. A later RFC or Spec can take one contract down the table to see whose workflows it affects.

| Role and requirements | Architectural choice to review | Observable scenario |
| --- | --- | --- |
| GiftUI Maintainer · 1.1–1.4 | Keep board dependencies outside Core. Publish extension contracts and attach support claims to maintained configurations. | Add a third-party adapter, change Core, and rerun compatibility checks for the configurations GiftUI owns. |
| Hobbyist / Experimenter · 2.1–2.4 | Provide a generic first-screen composition with a desktop display and a small presentation seam. | Run the counter without a board, then attach a region writer and list the platform glue required to keep the same screen. |
| Indie Developer — Known Hardware · 3.1–3.4 | A preset owns board defaults, exposes peripheral overrides and identifies tested combinations. Portable screen tests can run off-board. | Start with the defaults, change input configuration, find the applicable verification record and rerun the interaction test. |
| Commercial Application Developer · 4.1–4.4 | Pin release inputs. Expose declared limits, unresolved costs, diagnostic context and support ownership. | Rebuild a release, trace a failed capability requirement to its adapter, and identify what needs revalidation for an upgrade. |
| Hardware Integrator / Platform Porter · 5.1–5.4 | Provide public substitution, scheduling, driver bridging and explicit resource lifetime contracts. | Install an existing driver, run the UI from firmware, exercise failed startup and pending-transfer teardown, and package the integration with its checks. |
| Display / Component Vendor · 6.1–6.4 | Inject transport and keep board wiring outside the reusable device adapter. | Submit the same region on two transports, compare release behavior, and publish the tested configurations and demonstration. |
| Board / Devkit Vendor · 7.1–7.4 | Package a BSP or preset with wiring defaults, board revisions, and separately identified generic and optimized variants. | Exercise both variants and identify the driver and board revisions to which each result applies. |
| Community Maintainer · 8.1–8.4 | Allow independent composition and release. Record maintainer, release authority and reproducible checks. | A successor rebuilds a package using an existing adapter and releases an update that a separate consumer adopts. |
| QA / Test Infrastructure Author · 9.1–9.4 | A deterministic Test Host accepts scripted input, a clock and a recording adapter. Define comparable logical observations on hardware. | Replay pause/resume, capture a frame at a chosen point and locate the first differing observation in a device trace. The broader fidelity question in 9.4 is future work. |
| Product / Solution Integrator · 10.1–10.4 | One composition combines suppliers, records shared resource ownership and exposes compatibility before and after an update. | Combine board, display and input packages on shared SPI. Change one dependency and inspect the affected capabilities, reservations and checks. |

Start detailed design with the common first-screen and substitution paths. Use the porter and product scenarios to settle ownership, the indie and commercial scenarios to settle profile and diagnostic contracts, and the vendor, QA and maintainer scenarios to settle verification and release responsibilities. Carry each affected role ID into the relevant Spec and its observable checks.

### Assemble once at the application boundary

A generic integration supplies defaults for a first screen with a virtual display. A board preset selects the runtime, services, renderer, buffering and presentation, and documents its supported overrides. A custom assembly accepts the same responsibilities from product code. A product can start by supplying a synchronous region writer, then introduce its existing asynchronous driver without changing view or state code.

The composition records board and display revision, component versions, toolchain and flags, runtime, peripheral wiring, variant and buffering. Components contribute capabilities and reservations. Resolve known facts before activation and attach probe results when they become available. Expose these facts to client code, tooling and the Test Host. Bind test evidence, limitations and maintainer to the selected configuration. After an override or dependency update, compare the profiles and identify affected checks before extending a support claim.

### Drive a session

| Event | Proposed behavior | Observable outcome |
| --- | --- | --- |
| Start | Validate known constraints, attach borrowed resources, acquire Host-owned resources and run required probes. | A usable session, or a typed failure with outstanding acquisitions unwound and borrowed handles usable. |
| Request work | Mark work pending and wake the selected scheduler. | Rendering runs in the designated update context. |
| Update | Consume a bounded unit of input, timer or rendering work and observe transfer completions. | The caller can distinguish immediate work, next deadline, pending presentation and failure. |
| Submit a region | Pass layout, stride, region and storage to the adapter. Distinguish rejection, synchronous completion and accepted asynchronous work. | Rejection leaves storage with the producer. Acceptance records the point at which the producer may reuse it. |
| Request stop | Stop admitting frames. Abort any uncommitted frame according to the frame contract. Settle accepted transfers and detach callbacks before releasing their backing. | Completion of shutdown guarantees quiescence for this session. Firmware can keep running and use its peripherals. |

A platform runner can call the same update operation as a firmware loop. Keep wakeup handling active while stopping if that is how the driver delivers completion. A logical frame abort cannot recall pixels already transmitted or invalidate storage still being read by DMA.

For a shared SPI bus, the BSP owns arbitration. The display adapter borrows bus access under that policy. If stop arrives during a transfer, draining is the baseline candidate for a driver without cancellation. An adapter capable of cancellation may report confirmed quiescence. A cancellation request alone cannot release a buffer. The exact stop return type, progress guarantee under a stalled driver, and rules for same-instance restart require review.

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

## Public API Impact

Expose a supported construction path for a preset and public extension contracts for custom components. The author selects the Host at the entry point and supplies views, services, resources and explicit overrides. Provide operations equivalent to start, request work, bounded update and stop. A caller must be able to observe finished shutdown. A preset documents its actual assembly and available overrides.

Use direct conformance for existing components when semantics match. A thin language bridge can translate a borrowed driver handle, region, layout, storage and completion context. Document whether the bridge copies or borrows storage and who supplies it. A C-compatible source adapter is a candidate. A stable binary ABI requires a demonstrated independent binary consumer. Exact visibility, Swift types, error representation and product split remain under review.

## Capabilities Impact

At construction, check structural compatibility such as pixel layout and stride. Resolve application-visible features from the entire configured stack. A probe-dependent result starts unresolved. Default behavior must preserve that uncertainty. A required feature gates the workload that requires it as soon as the result is known. A diagnostic identifies the requirement, configuration and limiting component. An optional fallback is an explicit application choice.

With one controller and two adapters, only the adapter that exposes hardware scrolling can satisfy a hardware-scroll requirement. The analyzer may elect to redraw and incur a different cost. An unrelated screen remains usable. Application and tooling must agree for identical inputs and distinguish probe observations from configured declarations.

## Backend Impact

Keep rasterization and endpoint/session machinery reusable. The recording adapter and physical adapters consume the same region contract. The adapter states whether it copies or borrows pixels, its completion context, and what happens on refusal. Input and touch calibration remain with platform services. A display vendor can exercise one adapter against two transports. The board owner supplies hardware defaults and arbitration. Validate a multi-supplier configuration with both display and input on a shared bus.

## Static / Embedded Impact

Compose a bounded stack with explicit buffer capacities and backing lifetime. Specialization or generated bindings may be appropriate. List all generated and manual inputs. Keep dynamic discovery, heap allocation and an OS event loop optional for the integration as a whole and absent from the required Static path. Test construction, callbacks, wakeups, failures and shutdown with the Embedded compiler. Record executor or interrupt-context transitions and demonstrate that a queued completion cannot reference expired storage.

## Performance

Bounded progress matters to an application that shares its scheduler with the UI. Review whether an update can yield while presentation is pending and whether a completion can wake the scheduler. Trace-based tests can demonstrate these behaviors. Update duration, transfer throughput and bridge overhead are useful future measurements. Selecting benchmarks and setting numerical targets belongs to optimization work once workloads and instrumentation are available.

## Memory / Binary Size

Expose the owner, region, declared capacity and lifetime of storage where known. A borrowed reference identifies its originating reservation. An opaque driver may declare its private cost unknown. For example, a 240 × 320 tightly packed RGB565 frame occupies 150 KiB by construction. This is a property of that buffer configuration; whole-application RAM depends on additional reservations and lifetimes.

Preserve finite, zero-heap Static operation. The integration design must make explicit storage and lending possible. Automated attribution, linker-map reconciliation, high-water measurements and RAM, stack or flash budgets belong to resource-accountability work once measurement infrastructure exists.

## Alternatives

| Choice                                             | Why consider it                                                                                                                           | Trade-off and discriminator                                                                                                                     |
| -------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| Preset factories or explicit typed assembly        | Factories simplify known boards. Explicit assembly fits product-owned firmware.                                                           | Compare both with the same counter and adapter. Prefer shared lifecycle machinery if it keeps setup smaller and supports component replacement. |
| Host runner or application-driven update           | A runner simplifies desktop integration. Firmware needs to retain scheduler authority.                                                    | Prototype a runner over bounded update. Verify responsiveness while transfers are pending.                                                      |
| Drain or confirmed cancellation                    | Draining supports existing drivers. Cancellation can shorten shutdown when hardware guarantees quiescence.                                | Test both with delayed callbacks and a borrowed bus, including a driver without cancellation.                                                   |
| Direct conformance, source bridge or versioned ABI | Direct conformance minimizes glue. A bridge accommodates an existing driver. A binary contract may help independently shipped components. | Exercise two integrations and record ownership, copies, allocation and deployment needs.                                                        |

## Rejected Approaches

The prior candidate assessment recorded a no-go for its specific operation-major transfer strategy under the 4 MHz timing assumption. That disposition has limited applicability. The alternatives above have no documented review rejection for the proposed Host.

## Compatibility

Preserve portable imports and observable runtime behavior across profiles. Keep existing data, state and action interpretations and one-shot handoff behavior. Public API and binary stability guarantees for new integration interfaces remain open. A target profile records versions and the scope of its verification.

Extract the counter first. Classify each fixture responsibility as framework assembly, application behavior or instrumentation. Map each previous result to reuse with justification, refresh or unmet. For restricted P08 ownership paths, resolve or replace the affected mechanism and qualify the public counter before dependent analyzer adoption. Then migrate Signal Analyzer through the same Host, retain domain adapters and retire superseded production wiring after equivalent validation. Independently verify analyzer-scale behavior and declared storage constraints.

## Testing Strategy

| Workload | Checks and evidence |
| --- | --- |
| Clean external counter and recording adapter (EI-001–003) | Build from a clean package on all four target configurations. Scan imports and dependencies. Exercise the Canvas variant. Capture regions and compare against independent expected state and pixels. Count manual actions, maintained files, generated inputs and prerequisites for both candidate and control. |
| Lifecycle and analyzer migration (EI-004) | Inject startup failure after partial acquisition, submission refusal, delayed completion, frame abort and stop during DMA. Check storage release, callback quiescence and subsequent use of the shared bus. Exercise external and platform-driven execution. Qualify both application entry points. |
| Usability and release reconstruction (EI-005–006) | Have another developer follow each guide, replay pause/resume with scripted input and test clock, capture at fixed logical times and locate the first device divergence. Apply a peripheral override and update one dependency. Compare profiles, capabilities, cost and support claims. |
| Transport reuse and handover (EI-007–008) | Send the same region via two transports using unchanged adapter and view sources. Record wiring, declared copy behavior and completion. Give an independent maintainer the package, release authority and checks. Have a separate consumer adopt the resulting version. A local release rehearsal is sufficient. |
| Configured Host obligations | Run the two-adapter capability fixture before and after probe. Check a declared buffer size, a borrowed alias and an unknown driver reservation. Reproduce component versions and board revision from a clean checkout. |

Label results by source revision, compiler, flags and configuration. Record host rehearsal, target compilation and connected-device observations separately. Capture logical ordering under deterministic replay and label physical observations with their device configuration. These are planned checks. No qualifying runs for this revision are supplied.

## Risks

- A completion races with teardown. Delay completion and assert the lifetime of storage, callback context and borrowed hardware through quiescence.
- A public preset exposes internal generic types or hides generated setup. Audit imports and build the independent package with documented inputs only.
- Off-board tests can hide physical transfer faults. Label logical observations and exercise the corresponding hardware path separately.
- A smaller buffer satisfies the RAM budget but misses the refresh deadline. Verify partial submission support and record throughput as an optimization question.
- A dependency update invalidates evidence while retaining a familiar preset name. Record the exact configuration and rerun affected checks.

## Open Questions

| Decision or missing input | Evidence needed to close it |
| --- | --- |
| What bounds an update, where can callbacks run, and how are wakeups and errors delivered? | Desktop and firmware traces with reentry, timer and delayed-completion cases. Reconcile framework containment and client business errors before fixing the public surface. |
| Who allocates backing, how does stop progress if a driver stalls, and can the same instance restart? | Ownership review and fault injection for synchronous, uncancellable and cancellable drivers. Resolve restricted P08 paths before dependent adoption. |
| Which public products, binding forms and ABI guarantees are justified? | Clean consumer builds, two independent driver integrations, compiler and footprint evidence. |
| Which configurations can maintainers support? | Name the release owner, tested revisions, hardware evidence and update policy. |
| Which facts must reside on a Static device? | Compare generated metadata with runtime reporting for known and probe-dependent capabilities. |

## Deferred and Follow-up Work

| Existing record | Disposition and revisit trigger |
| --- | --- |
| FW-016, FW-030 | Distribution topology and integration experience feed this RFC. Revisit broader packaging once clean-consumer results justify additional products. The minimal public consumption path stays in scope. |
| EXP-002, SPIKE-014 | Existing preparation and external-access baseline. Refresh applicable evidence when source, visibility, toolchain or configuration changes. |
| SPIKE-068 | Retain the transfer-bound finding as candidate-specific evidence. Revisit its applicability when a materially different transfer strategy or a verified target configuration is available. |
| FW-035 | Generated frontends concern application authoring. Revisit if an independent frontend needs the boundary. |
| FW-038 | Review shared fixture ownership at extraction. Retire duplicate orchestration only after equivalent coverage is demonstrated. |
| FW-041 | Public Host failure ownership is an **open blocker** above. Resolve it before adopting dependent public interfaces. |

Registry operation, third-party certification and separate release pipelines remain independent product choices. No new tracking IDs are assigned here.

### Simulator and resource-accountability work

**Simulator (Vision only).** The intended use is to explore a target configuration away from its board and understand discrepancies observed on hardware (roles 2, 3 and 9). The concept, fidelity model, public interface and delivery scope are open. Revisit when the intended workflows and fidelity requirements can be designed. The current Test Host provides controllable dependencies and recorded outputs for tests.

**Resource accountability and optimization.** Design attribution and measurement infrastructure, representative workloads and reproducible controls before proposing numerical budgets or performance gates. Revisit once these inputs exist. The integration boundary already identifies owners, declared capacities, aliases and unknown costs.

## Decision Summary

After RFC approval, extract separately reviewable decisions on (1) external composition and extension boundaries, (2) session progress, failure and transfer ownership, and (3) publication of effective capabilities, reservations and profile evidence by the configured Host. Confirm their relationship to existing owner decisions before assigning ADR identifiers. No alternative, threshold or support claim is approved by this draft.

## References

- [Accepted PROPOSAL-007](../proposals/proposal-007-external-application-integration.md)
- [Host role requirements matrix](https://chatgpt.com/library?file_id=libfile_fde3_f-e84ef91300f88191b5de57b1d6f568e4_c48ec1f220fc8191b52a58c10f6e9ec5&account_id=personal)
- [Runtime-derived records and scoped model access](rfc-014-runtime-derived-records-and-scoped-model-access.md)
- [Counter Host fixture](../../Tests/ContractFixtures/SPEC015/RuntimeDerived/CounterHostOwner.swift) and [pipeline fixture](../../Tests/ContractFixtures/SPEC015/RuntimeDerived/CounterPipelineOwner.swift)
- [External consumer access baseline](../spikes/spike-014-external-consumer-access-baseline.md) and [candidate transfer bound](../spikes/spike-068-candidate-transfer-bound.md)
