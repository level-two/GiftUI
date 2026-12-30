---
id: PROPOSAL-007
feature: external-application-integration
title: External Application and Backend Integration
status: accepted
authors:
  - codex
created: 2026-10-05
updated: 2026-12-30
proposal: []
related_rfcs:
  - RFC-013
  - RFC-002
  - RFC-003
  - RFC-005
  - RFC-006
related_adrs:
  - ADR-006
  - ADR-007
  - ADR-008
  - ADR-010
  - ADR-033
related_specs:
  - SPEC-002
  - SPEC-009
  - SPEC-012
  - SPEC-013
  - SPEC-014
  - SPEC-015
related_future_work:
  - FW-016
  - FW-022
  - FW-030
related_explorations:
  - EXP-002
related_spikes:
  - SPIKE-014
supersedes: []
superseded_by: []
target_milestone: null
---

# PROPOSAL-007: External Application and Backend Integration

## Summary

A product should be able to start a GiftUI session inside its own execution environment and retain control of the surrounding application. We propose the configured Host as the public boundary that coordinates a compatible UI stack, its access to product resources and the lifetime of that session. An application selects a generic integration, a maintained preset or a custom assembly at its entry point. All three paths must expose the effective capabilities, declared resource reservations and reproducible target profile of the assembled stack. An integration author must be able to replace a component, verify the resulting configuration and release a compatible update through public contracts.


**Accepted baseline · 5 October 2026.** The maintainer accepted EI-001–005 and the original constraints, including the requirement to set measured flash, RAM and stack ceilings before implementation. The accepted revision below retains EI-001–005 and replaces the original numerical-ceiling requirement with the revised resource policy in Constraints.

**Revision accepted · 28 November 2026.** The maintainer explicitly accepted this revision with the instruction “please mark proposal 007 as accepted and commit”. Acceptance covers the configured Host obligations in Scope, design review against all ten roles, EI-006–008, and the revised resource policy in Constraints. The additional integration checks under Success Criteria provide evidence for RFC review. This acceptance authorizes RFC design. RFC, ADR and specification approvals retain their own decision gates.

**Revision accepted · 27 December 2026.** Eugene explicitly approved one
Static configuration per Host in this Proposal and in I4 and I5. The
previous revision at `7fdf9549` in this file exercised profile equivalence.
The smaller matrix simplifies ongoing integration and requires a Pi 1
port. That revision changed Constraints and the evidence for EI-001–004.
It retained the original setup comparison until the amendment below.
The [transition review](../reviews/rfc-013/q06/static-runtime.md)
tracks the contract and source gaps. This scope decision leaves ADR,
Specification and implementation gates in place.

**EI-003 amendment accepted · 27 December 2026.** Eugene chose
[option C](../iterations/iteration-003-review/proposal-007-acceptance.md#ei-003-amendment--2026-12-27).
At `163c8e0e` this Proposal used reductions in manual steps and maintained
files to assess integration effort. The earlier implementation was a
prototype. Recreating it would give a poor measure of what an application
author must own. The revised Constraints and EI-003 assess the supported
workflow directly. RFC-013 Q07 and ITERATION-004 revision 16 follow this
decision. The target matrix and Analyzer requirements remain unchanged.

**Effective capabilities amendment accepted · 30 December 2026.**
Eugene [approved separate requirement sets](../iterations/iteration-003-review/proposal-007-acceptance.md#effective-capabilities-amendment)
on one stack configuration. The previous evidence and scope at `d6678549`
kept independent content usable on the same Host after rejecting a strict
use. That left a declared need unmet in a running session. The revised
check requires complete coverage before activation and a visible notice
when the stack selects a permitted alternative. EI-001–008 and the
iteration commitments remain unchanged.

## Problem

Creating an external application requires separating GiftUI framework setup from Signal Analyzer's application-specific code. Copying bootstrap code, source lists or storage offsets makes the consumer responsible for framework internals. Firmware teams also need to determine how UI work fits their scheduler and when existing drivers can safely reuse shared storage and peripherals.

The preparation study found that a separately named consumer could compile portable declarations with both native Swift and the Embedded compiler, yet could not name `DisplayTarget` or `HostPresetBootstrap` through the package boundary. Pi and nRF already shared raster, session and endpoint machinery. The adoption gap was access to supported construction and application-independent inputs. These observations describe the preparation baseline. [Baseline study](../spikes/spike-014-external-consumer-access-baseline.md)

## Motivation

A clean Swift package establishes public access independently of application code. Signal Analyzer exercises the public Host with state, input, rendering and target-specific resource constraints on all three Static configurations. The [integration scope](../iterations/iteration-004-backend-and-application-integration.md#preparation-before-host-implementation) separates these checks.

## Users / Use Cases

| Starting point | What the developer supplies | Expected result |
| --- | --- | --- |
| Experiment without hardware | A view and a generic integration with a virtual display | Run the first screen locally, then replace presentation with a region-write adapter. Keep the view, state transitions and interaction tests. |
| Application on known hardware | A maintained Host Preset and the documented display, input or resource overrides | Run with board defaults, inspect the selected components, and identify which combination and board revision have been verified. |
| Product with existing firmware | A composition of existing drivers, platform services, scheduler and explicit storage or handles | Start and stop the UI inside the product. Replace one component through its public contract while other firmware clients continue using shared peripherals. |

A standalone demo may let a preset own setup and drive the session. A product replacing an existing UI can supply its event loop, drivers and storage at the same boundary. For incremental adoption, verify that an independent client can continue using a shared service after GiftUI stops. A fixture can establish this ownership guarantee. Running two full graphics stacks on one surface also requires a presentation authority and a handover policy. That migration scenario remains Future Work.

Use the role scenarios to design and review the public integration contracts. Each row identifies a question that the corresponding RFC or Spec should answer.

| Role                                  | Design question                                                                          | Observable result                                                                                                            |
| ------------------------------------- | ---------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| GiftUI Maintainer                     | How can Core evolve independently of hardware while keeping support commitments bounded? | Add an external adapter through public contracts and rerun checks for the named reference configurations.                    |
| Hobbyist / Experimenter               | What does it take to go from a first desktop screen to a custom display?                 | Start with the generic integration, replace presentation, and keep the same view and state.                                  |
| Indie Developer — Known Hardware      | Which board defaults and overrides have been verified?                                   | Start from a preset, configure input and rerun screen tests off-board.                                                       |
| Commercial Application Developer      | Can a team reproduce a release, diagnose an incompatibility and plan an upgrade?         | Rebuild from pinned inputs and identify the limiting component, declared constraints and support owner.                      |
| Hardware Integrator / Platform Porter | How can existing drivers, a scheduler and borrowed peripherals participate?              | Replace one component, exercise normal operation and failed startup, then verify safe release after an outstanding transfer. |
| Display / Component Vendor            | Can one device adapter serve multiple boards?                                            | Demonstrate the same adapter with two injected transports and publish the verified combinations.                             |
| Board / Devkit Vendor                 | How does a BSP or preset express wiring, defaults and optimized variants?                | Identify the revisions and dependencies verified for each variant.                                                           |
| Community Maintainer                  | Can someone else reproduce the checks and take over a package?                           | Transfer release authority and have a separate consumer adopt the successor’s release.                                       |
| QA / Test Infrastructure Author       | Which dependencies and observations make a UI interaction repeatable?                    | Control time, input and completion. Compare recorded state and frames with device observations at the same logical points.   |
| Product / Solution Integrator         | What changes when a product updates a component from another supplier?                   | Verify arbitration of a shared peripheral, compare profiles and rerun affected compatibility checks.                         |

## Goals

- Run portable views in a clean consumer package and move between a virtual display, known hardware and a custom assembly.
- Reuse existing drivers across language boundaries and replace one component through a public contract.
- Let firmware retain ownership of its scheduler, storage and peripherals across UI sessions.
- Expose the assembled stack's capabilities, declared resource reservations and configuration to applications and tools.
- Enable independent verification, upgrades and maintenance of integrations.

## Non-goals

The reference work reuses the existing raster foundation. New graphics backends, general application lowering, a replacement Static runtime, a language-neutral frontend ABI, and deployment or flashing tools remain outside this investment. A bridge to an existing driver is within scope.

Operating a registry, certifying third-party integrations and establishing separate release pipelines are independent product decisions. The reference delivery can demonstrate these contracts within one repository.

## Constraints

**Accepted resource policy · 28 November 2026.** Defer setting numerical consumer ceilings until representative workloads, controls and instrumentation exist. For this integration, require declared reservations, capacities, owners, lifetimes, aliases and unknown costs. Finite zero-heap Static execution remains required.

Existing accepted ADRs and implemented specifications govern component ownership, visibility and runtime semantics until amended through their own review. Package names, factory signatures and binary ABI guarantees remain design decisions.

- Support the three Static targets listed under Success Criteria. Runtime guarantees are independent of library linkage.
- Keep Static execution finite and zero-heap with explicit storage and build inputs. Identify owned and borrowed storage, declared capacities and unknown driver costs.
- Keep portable views independent of board packages and reference-application bootstrap code.
- Preserve borrowed storage until transfer completion or confirmed cancellation. Support drivers that cannot cancel and firmware that continues after UI shutdown.

## Success Criteria

EI-003 uses the amended setup criterion. EI-001, EI-002, EI-004 and EI-005 retain their original scope. EI-006–008 were accepted on 28 November 2026. Their use as design scenarios can begin during RFC review.

| ID | Observable outcome |
| --- | --- |
| EI-001 | A separately named clean package builds portable presentation through focused public products. It imports only `GiftUI` and needs no privileged access, copied framework source lists or Analyzer dependency. |
| EI-002 | An external recording display adapter replaces presentation through the same Host lifecycle and reuses the supplied endpoint, session and raster machinery. Capture shows what was submitted and when the adapter returned the buffer. |
| EI-003 | On each target the application author can add the public dependencies, select a preset, supply the root view, application state and required inputs, and start the Host. An integrator can replace the display through documented bindings. Neither path requires wiring framework internals, reimplementing validation or runtime lifecycle, copying Analyzer bootstrap code or calculating framework storage offsets. Document prerequisites, generated inputs and client responsibilities. |
| EI-004 | Signal Analyzer uses the supported Host. Retire analyzer-specific framework assembly while preserving justified application adapters. Verify identity, state/action meaning, layout, render order, frame abort, publication and one-shot handoff semantics, typed failures and resource guarantees on the three Static configurations below. |
| EI-005 | An application author and an adapter author can follow their respective guides to reproduce setup, customize the stack, diagnose an incompatibility and identify migration and support obligations. Record the evidence, limitations and disposition for each outcome. |
| EI-006 | From a clean consumer checkout, build Signal Analyzer with a board vendor's preset and a separately supplied display adapter. Run the documented defaults, then apply a documented peripheral override. Identify the board revision, wiring, generic or optimized variant, and which configuration has verification evidence. Replay the analyzer trace off-board. Update one dependency, rebuild, and compare the profiles, effective capabilities and resource limits. Rerun affected checks and record which support claims carry forward or need device verification. |
| EI-007 | Run the same device adapter with two transport implementations supplied by the composition. Submit the same test region through each and compare pixel layout, completion and buffer release against the adapter contract. Both runs must use the same adapter and portable application source. Document transport-specific wiring and the bridge’s declared copy and allocation behavior, and the configurations the adapter author can support. |
| EI-008 | Hand a versioned sample integration, its compatibility evidence and release authority to a second maintainer. Starting from the published instructions, the successor reproduces the checks and releases an update. A separate consumer application selects the new version and passes its integration check. Record the release identifier, tested revisions, known limits, upgrade steps and who now owns support. A release rehearsal may use a local package source. |

Three reference Hosts exercise different integration responsibilities. The **macOS native application Host** participates in a native application lifecycle. The **Linux display Host on Raspberry Pi** binds a session to Linux display and input services. The **Zephyr-based generic embedded Host**, validated on nRF52840, attaches to an RTOS application whose board configuration supplies wiring and devices.

Evaluate **macOS Static**, **Raspberry Pi 1 ARMv6 Static** and **nRF52840-DK Embedded Static** with the appropriate project-local toolchains. Record source, build inputs and configuration for each result. Report host rehearsal, actual target compilation and connected-device observations separately. Setup step and file counts are optional observations. EI-003 requires no comparison with an earlier implementation.

Use a deterministic Test Host with an injected clock, scripted input, controlled transfer completion and frame capture. Pause and resume a fixed analyzer trace, then compare state and output at named logical points on the device. Record the first divergence in logical state or output and identify any observations that need a device. Exercise failed startup, rejected submission, delayed completion during shutdown and subsequent use of the borrowed peripheral. A recording adapter establishes software-visible behavior. Claims about bus timing, DMA completion and actual presentation require connected evidence. Record submission, storage release and physical presentation separately wherever the target exposes them. An unobservable physical outcome remains unknown.

### Evidence for each Host obligation

| Obligation | Verification and passing result |
| --- | --- |
| Effective capabilities | Keep the controller fixed and replace its scrolling adapter with a region-write adapter. Compare separate sets of application requirements on the same region-only configuration. A requires hardware scroll, B prefers it but permits redraw, and C needs no scroll. A+B+C fails before activation and identifies A, the configuration and the limiting adapter. B+C reports the substitution and starts if the combined workload fits. C alone starts without a scroll dependency. The application integration and configuration tool agree on each result. For a probe-dependent capability, observe the pending result before startup and the resolved result after the probe. |
| Resource declarations | Lend a buffer to the driver and follow both references to one reservation with a declared capacity, owner and lifetime. An opaque driver reports its private storage cost as unknown. |
| Reproducible target profile | Give a second developer the recorded release inputs. From a clean checkout they reproduce the component versions, board revision, buffering policy and limits. Compare the declared configuration with startup observations and identify claims that still require a hardware probe. Repeat after the single-component update in EI-006. |

### Integration checks for RFC review

| Exercise | Passing observation |
| --- | --- |
| Connect a real foreign-language driver | The external consumer runs through the documented bridge. Its integration author can identify handle ownership, copies, allocation and completion context. |
| Replace a pointer input source | A contact tied to the eligible presented revision can activate the control. A stale or unknown observation produces no activation. Replacing the source preserves sequence and cancellation behavior. |
| Supply platform storage | A suitable borrowed buffer satisfies the declared reservation. Insufficient capacity or unsuitable placement is diagnosed before dependent work is admitted. |
| Fail partway through startup | The product receives the primary failure. Completed acquisitions unwind in dependency-safe order. A second client can still use the borrowed service. |

These checks describe evidence to collect. The working paper reports no new device results.

## Scope

The application author selects a preset or supplies documented overrides. The integration author composes compatible subsystems. Each subsystem author decides which internal components warrant independent replacement. For example, a vendor may expose a transport choice inside a raster subsystem while a board preset keeps that choice private. A public extension point needs a concrete consumer and a way to check compatibility.

The common Host coordinates admission and handoff of UI work, progress, failure, resource lifetime and observable presentation. The reference Hosts reuse the current raster path. Pixel formats, strip geometry, buffering and transport belong to that realization. The common boundary should allow a future graphics subsystem to be evaluated against the same semantic obligations.

| Owner | Responsibility |
| --- | --- |
| Application | Defines portable presentation and behavior, selects configuration and lends product-owned resources. Its lifetime can extend beyond the UI session. |
| Host | Constructs or attaches components, validates the assembly, coordinates startup, frame processing and shutdown, and exposes the effective configuration to clients and tools. |
| Runtime and renderer | The runtime preserves identity, state, action and frame semantics. The renderer produces output in the agreed surface format. A buffering policy identifies storage, lifetime and reuse conditions. |
| Platform services and BSP | Adapt clocks, wakeups and input. The board support package supplies wiring, peripheral handles and arbitration for shared hardware. |
| Presentation adapter in the reference raster path | Accepts the agreed pixel layout and regions, reports submission errors and completion, and declares when the producer may reuse the pixels. A reusable device adapter receives its transport from the composition. |

Use direct conformance for an existing driver whose interface fits. When a language or calling convention differs, a thin bridge can translate the handle, region, stride, storage and completion into the driver's existing operations. Specify who initializes and releases the handle, whether submission borrows or copies pixels, where completion runs and how it wakes the scheduler. This lets an existing C driver serve a Swift application while retaining its tested transport and arbitration code. The choice to publish a stable binary ABI requires evidence from independent integrations.

The application may use a platform-driven loop or advance pending UI work in bounded steps from its own scheduler. The scheduler needs to know when more work is ready, when a deadline is due and whether presentation is pending. A failed startup releases Host-owned acquisitions and restores borrowed resources to a usable state. Shutdown settles accepted work before releasing storage or callback state. The UI can then stop while the application continues.

The containing environment retains authority over its event loop and shared services. The composition identifies who may present to the surface and who arbitrates access. Preserve the synchronous one-shot producer and its borrow scope. A backend that retains a permitted, separately owned payload for a later transfer must account for that payload until retirement. Device completion cannot extend the producer’s borrow or authorize replay of admitted work.

Consider a display transfer in progress when firmware requests shutdown. Until completion or confirmed cancellation, the driver can still read the buffer. The Host must preserve that lifetime and prevent late callbacks from reaching destroyed state. The BSP retains authority over the bus throughout. A porter can use this case to verify lifetime and bus ownership with a driver that cannot cancel.

### Configured Host obligations

**Effective capabilities.** Each relevant component contributes its constraints or support to a shared capability resolver. The Host exposes the result to application code, configuration tools and the Test Host. Type compatibility is checked during construction. A requirement that depends on a hardware probe remains explicitly unresolved until the probe completes. A diagnostic identifies the requirement, the limiting component and the configuration involved.

Validate the provision against the selected component’s requirements before advertising the configuration as usable. A busy bus or failed transfer is an operational result and does not by itself change the effective capability set.

The client declares its needs. The stack selects implementations and reports the outcome. If a declared need cannot be met, fail the build, assembly or startup before activation. If a preferred implementation cannot be used but a permitted alternative satisfies the required behavior and resource limits, report the substitution and proceed. The application need not query graphics support or select an implementation at runtime.

For example, a region-write adapter can prevent use of hardware scrolling even when the controller supports it. A strict hardware requirement then prevents startup. A component permitting software redraw can run if the stack can provide it within the validated limits. Exercise these cases using [separate requirement sets](#evidence-for-each-host-obligation).

**Resource declarations.** Distinguish what a component requires, what the assembly supplies and what has been verified. Identify each reservation’s capacity, region, provider, owner, permitted consumer and release condition. Check alignment and accessibility where the driver requires them. Firmware may lend a suitably placed buffer and delegate bus access to an existing arbiter. Attribute costs to the runtime, integration or external platform as appropriate. Preserve the Static allocation guarantees through setup, frame processing and teardown. A borrowed buffer refers to its original reservation. A driver may have opaque private costs, which remain explicitly unknown. For example, a tightly packed 240 × 320 RGB565 frame declares 150 KiB of pixel storage. This value follows from the configuration and covers that buffer alone.

**Reproducible target profile.** Record the hardware revision, dependencies and toolchain, runtime profile, selected services, adapter, buffering policy, effective capabilities and limits. Derive the profile from the selected components and their configuration. Mark facts that need hardware confirmation. The profile should let another team reproduce a configuration and identify what needs retesting after changing one component.

**Input and presentation.** A replaceable adapter supplies input observations. Preserve bounded pointer admission and the association between a contact and the physical presentation revision observed at input time. Stale or unknown observations cannot be relabelled against a newer screen. The RFC should determine where normalization and correlation belong.

**Application resources.** The product supplies the asset bindings required by its configured application. Preserve existing resource identity, validity and lifetime guarantees across the session. Packaging, compiling and loading assets belong to a separate resource design.

### Integration and support

For each path the developer can inspect the assembled configuration. The first-screen guide identifies dependencies, generated inputs, toolchain, manual steps and application-owned files. A preset author documents its defaults and which overrides retain the support claim.

GiftUI should expose focused consumption products and extension contracts. The dependency direction runs from presets and board integrations toward the reusable components. GiftUI maintainers can evolve Core and test a bounded set of reference configurations. A vendor or community maintainer can reuse a device adapter, supply a BSP or publish a preset without patching Core. A package for every combination of runtime, board and display would multiply release obligations.

The maintainer of an integration identifies its owner, supported versions, generic and optimized variants, tested configurations, limitations and upgrade path. A product integrator can then combine components from several suppliers and repeat the assembly checks after an update. A successor maintainer should be able to reproduce the tests and exercise release authority.

## Risks

- A display transfer can outlive a shutdown request. Reusing storage early or delivering a late callback can corrupt pixels or access destroyed state.
- Controller capabilities can overstate what the selected adapter exposes. A screen can depend on scrolling that the assembly cannot provide.
- Counting borrowed storage twice or treating private driver costs as zero distorts the RAM budget. Strip buffers also require sufficient transfer throughput.
- Replay can establish logical behavior while missing physical timing or DMA faults. Those claims require device observations.
- Supporting every combination of runtime, board and display would multiply maintenance obligations.

## Open Questions

- Which existing endpoint, session and execution contracts suffice for all three Hosts? How can existing consumers migrate while raster-specific dependencies move behind the presentation boundary?
- What minimum public bindings are needed for supplied storage, pointer observations and externally driven progress? Which startup and retirement failures must the product be able to distinguish?
- Do independent integrations need a stable public binary ABI?
- Which configurations can each maintainer commit to supporting once conformance evidence is available?

## Deferred and Follow-up Work

**[Simulator (Vision)](../future-work/fw-022-contract-accurate-embedded-target-simulator.md).** The intended experience is to explore a target configuration away from the board. Workflows, fidelity, hardware modeling and public interfaces require a separate concept. Revisit when the target users and observations to reproduce have been defined. The deterministic Test Host in this proposal supplies a clock, scripted input and recorded output for repeatable software tests.

**Resource accountability and optimization.** Once representative workloads, controls and instrumentation exist, investigate whole-stack attribution, RAM and stack peaks, linked flash size, transfer latency and throughput. Establish numerical budgets and performance criteria in that work. Current integration checks cover explicit ownership, declared capacities and finite zero-heap Static execution.

**Simulation and tooling.** Off-board checks should be runnable by an external test runner. IDE integrations, optional tree introspection and accessibility tooling require separate design. Swift Package Traits are a candidate for optional instrumentation. The ordinary application build must retain its runtime-profile guarantees.

**Migration and hardware diversity.** GiftUI Try, compatibility facades and generalized dual-stack presentation are later adoption options. A future Hardware Validation Lab may use e-paper or accelerated displays to challenge assumptions about physical presentation and resource retirement. These candidates carry no reference-port commitment.

**Resource systems.** General allocators, shared-resource arbitration frameworks, asset pipelines, adaptive caches and resource-aware simulation remain separate investments. Existing platform managers can participate through the integration boundary.

## References

- *GiftUI — Composable Host Infrastructure*, architecture working paper, §§4.7, 13 and 17–24 (design input).
- [GiftUI Vision](../VISION.md)
- [GiftUI Principles](../PRINCIPLES.md)
- [GiftUI MVP Scope](../iterations/iteration-001-mvp.md)
