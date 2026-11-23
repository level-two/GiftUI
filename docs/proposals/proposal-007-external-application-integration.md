---
id: PROPOSAL-007
feature: external-application-integration
title: External Application and Backend Integration
status: draft
authors:
  - codex
created: 2026-10-05
updated: 2026-11-23
proposal: []
related_rfcs: []
related_adrs: []
related_specs: []
related_future_work: []
related_explorations: []
related_spikes: []
supersedes: []
superseded_by: []
target_milestone: null
---

# PROPOSAL-007: External Application and Backend Integration

## Summary

Adopt the configured Host as the public integration boundary for external applications and hardware integrations. An application selects a generic integration, a maintained preset or a custom assembly at its entry point. All three paths must expose the effective capabilities, resource costs and reproducible target profile of the assembled stack. An integration author must be able to replace a component, verify the resulting configuration and release a compatible update through public contracts.

## Problem

Creating an external application requires separating GiftUI framework setup from Signal Analyzer's application-specific code. Copying bootstrap code, source lists or storage offsets makes the consumer responsible for framework internals. Firmware teams also need to determine how UI work fits their scheduler and when existing drivers can safely reuse shared storage and peripherals.

## Motivation

The counter and Signal Analyzer answer two adoption questions. The counter demonstrates that a new consumer can start from a clean Swift package. Migrating Signal Analyzer exercises the same public integration with state, input, rendering and target-specific resource constraints. Together they provide a concrete stack-validation objective. The shared presentation and four-target baseline come from [ITERATION-001’s exit criteria](../iterations/iteration-001-mvp.md#mvp-exit-criteria).

## Users / Use Cases

| Starting point | What the developer supplies | Expected result |
| --- | --- | --- |
| Experiment without hardware | A view and a generic integration with a virtual display | Run the first screen locally, then replace presentation with a region-write adapter. Keep the view, state transitions and interaction tests. |
| Application on known hardware | A maintained Host Preset and the documented display, input or resource overrides | Run with board defaults, inspect the selected components, and identify which combination and board revision have been verified. |
| Product with existing firmware | A composition of existing drivers, platform services, scheduler and explicit storage or handles | Start and stop the UI inside the product. Replace one component through its public contract while other firmware clients continue using shared peripherals. |

Display vendors supply reusable adapters. Board vendors supply wiring and presets. Commercial teams and product integrators need reproducible builds and support information when combining suppliers or upgrading a component. QA engineers need repeatable time, input and frame capture. GiftUI and community maintainers need to reproduce checks and transfer responsibility for releases.

## Goals

- Run portable views in a clean consumer package and move between a virtual display, known hardware and a custom assembly.
- Reuse existing drivers across language boundaries and replace one component through a public contract.
- Let firmware retain ownership of its scheduler, storage and peripherals across UI sessions.
- Expose the assembled stack's capabilities, resource costs and configuration to applications and tools.
- Enable independent verification, upgrades and maintenance of integrations.

## Non-goals

Operating a registry, certifying third-party integrations and establishing separate release pipelines are independent product decisions. The reference delivery can demonstrate these contracts within one repository.

## Constraints

- Support the four target configurations listed under Success Criteria. Static and Dynamic describe runtime behavior independently of library linkage.
- Keep Static execution finite and zero-heap with explicit storage and build inputs. Establish numerical flash, RAM and stack ceilings against a matched control before implementation.
- Keep portable views independent of board packages and reference-application bootstrap code.
- Preserve borrowed storage until transfer completion or confirmed cancellation. Support drivers that cannot cancel and firmware that continues after UI shutdown.

## Success Criteria

| ID | Observable outcome |
| --- | --- |
| EI-001 | A separately named counter/status application, including its Canvas variant, builds through focused public products. Its portable presentation imports only `GiftUI`. It requires neither privileged package access nor copied framework source lists or an analyzer dependency. |
| EI-002 | An external recording display adapter replaces presentation through the same Host lifecycle and reuses the supplied endpoint, session and raster machinery. Capture shows what was submitted and when the adapter returned the buffer. |
| EI-003 | For each target, the supported path requires fewer manual actions and fewer user-maintained infrastructure files than a reproduced equivalent control. Inventory generated inputs and hidden prerequisites. Eliminate copied analyzer bootstrap and handwritten framework storage offsets. |
| EI-004 | Both the counter and Signal Analyzer use the supported Host. Retire analyzer-specific framework assembly while preserving justified application adapters. Verify identity, state/action meaning, layout, render order, frame abort, publication and one-shot handoff semantics, typed failures and resource guarantees on the four configurations below. |
| EI-005 | An application author and an adapter author can follow their respective guides to reproduce setup, customize the stack, diagnose an incompatibility and identify migration and support obligations. Record the evidence, limitations and disposition for each outcome. |
| EI-006 | From a clean consumer checkout, build Signal Analyzer with a board vendor's preset and a separately supplied display adapter. Run the documented defaults, then apply a documented peripheral override. Identify the board revision, wiring, generic or optimized variant, and which configuration has verification evidence. Replay the analyzer trace off-board. Update one dependency, rebuild, and compare the profiles, effective capabilities and resource limits. Rerun affected checks and record which support claims carry forward or need device verification. |
| EI-007 | Run the same device adapter with two transport implementations supplied by the composition. Submit the same test region through each and compare pixel layout, completion and buffer release against the adapter contract. Both runs must use the same adapter and portable application source. Record transport-specific wiring, bridge copies or allocations, and the configurations the adapter author can support. |
| EI-008 | Hand a versioned sample integration, its compatibility evidence and release authority to a second maintainer. Starting from the published instructions, the successor reproduces the checks and releases an update. A separate consumer application selects the new version and passes its integration check. Record the release identifier, tested revisions, known limits, upgrade steps and who now owns support. A release rehearsal may use a local package source. |

Evaluate **macOS Dynamic**, **macOS Static**, **Raspberry Pi 1 ARMv6 Dynamic** and **nRF52840-DK Embedded Static** with the appropriate project-local toolchains. Record source, build inputs and configuration for each result. Report host rehearsal, actual target compilation and connected-device observations separately. A blocked baseline needs a reproducible equivalent control before it can support a numerical improvement claim.

Use a deterministic Test Host with an injected clock, scripted input, controlled transfer completion and frame capture. Pause and resume a fixed analyzer trace, then compare state and output at named logical points on the device. Record the first divergence and measure physical latency separately. Exercise failed startup, rejected submission, delayed completion during shutdown and subsequent use of the borrowed peripheral. A recording adapter establishes software-visible behavior. Hardware verification covers bus timing, DMA completion and actual presentation.

### Evidence for each Host obligation

| Obligation | Verification and passing result |
| --- | --- |
| Effective capabilities | Keep the controller fixed and swap a scrolling adapter for a region-write adapter. The application, configuration tool and simulator agree on the resolved support for each assembly. The required-scroll screen identifies the configuration and limiting adapter, the optional-scroll screen selects redraw, and the independent screen still runs. For a probe-dependent capability, observe the pending result before startup and the resolved result after the probe. |
| Whole-stack resource costs | Reconcile the 135 KiB pixel-storage difference with a linker map or allocation trace. Lend one buffer to the driver and trace both references to a single reservation with its owner, region and lifetime. Add a driver with undisclosed private storage. Its cost must appear as unknown and the reported headroom must remain provisional. Label each figure by its source. |
| Reproducible target profile | Give a second developer the recorded release inputs. From a clean checkout they reproduce the component versions, board revision, buffering policy and limits. Compare the device and simulator profiles for the same inputs, including which claims still require a hardware probe. Repeat after the single-component update in EI-006. |

## Scope

The Host assembles one compatible stack and coordinates its lifetime. Application code supplies views, state, actions, services, resources and configuration.

| Owner | Responsibility |
| --- | --- |
| Application | Defines portable presentation and behavior, selects configuration and lends product-owned resources. Its lifetime can extend beyond the UI session. |
| Host | Constructs or attaches components, validates the assembly, coordinates startup, frame processing and shutdown, and exposes the effective configuration to clients and tools. |
| Runtime and renderer | The runtime preserves identity, state, action and frame semantics. The renderer produces output in the agreed surface format. A buffering policy identifies storage, lifetime and reuse conditions. |
| Platform services and BSP | Adapt clocks, wakeups and input. The board support package supplies wiring, peripheral handles and arbitration for shared hardware. |
| Presentation adapter | Accepts the agreed pixel layout and regions, reports submission errors and completion, and declares when the producer may reuse the pixels. A reusable device adapter receives its transport from the composition. |

Use direct conformance for an existing driver whose interface fits. When a language or calling convention differs, a thin bridge can translate the handle, region, stride, storage and completion into the driver's existing operations. Specify who initializes and releases the handle, whether submission borrows or copies pixels, where completion runs and how it wakes the scheduler. This lets an existing C driver serve a Swift application while retaining its tested transport and arbitration code. The choice to publish a stable binary ABI requires evidence from independent integrations.

The application may use a platform-driven loop or advance pending UI work in bounded steps from its own scheduler. The scheduler needs to know when more work is ready, when a deadline is due and whether presentation is pending. A failed startup releases Host-owned acquisitions and restores borrowed resources to a usable state. Shutdown settles accepted work before releasing storage or callback state. The UI can then stop while the application continues.

Consider a display transfer in progress when firmware requests shutdown. Until completion or confirmed cancellation, the driver can still read the buffer. The Host must preserve that lifetime and prevent late callbacks from reaching destroyed state. The BSP retains authority over the bus throughout. This case should drive the choice of drain or cancellation semantics, including support for a driver that cannot cancel.

### Configured Host obligations

**Effective capabilities.** Building on the [Capability System proposal’s goals](proposal-004-capability-system.md#goals), each relevant component contributes its constraints or support to a shared capability resolver. The Host exposes the result to application code, configuration tools and simulation. Type compatibility is checked during construction. A requirement that depends on a hardware probe remains explicitly unresolved until the probe completes. A diagnostic identifies the requirement, the limiting component and the configuration involved.

For example, a controller may support hardware scrolling while its selected adapter exposes only region writes. A screen requiring hardware scrolling must receive a diagnostic. An analyzer that permits redraw can choose that fallback and account for its cost. A screen with no scrolling requirement can continue to use the same Host.

**Whole-stack resource costs.** To make the [Vision’s resource-accountability goal](../VISION.md#make-resource-costs-understandable-and-actionable) observable at the integration boundary, identify the owner, region and lifetime of known reservations for runtime state, assets, renderer scratch, buffers and driver storage. Count a borrowed buffer once. Include firmware reservations when available and mark opaque costs as unknown. Distinguish exact configuration arithmetic, linked sizes, modeled costs and workload measurements. Tools should be able to report provisional headroom before flashing a board.

For a tightly packed 240 × 320 RGB565 display, a full frame takes 150 KiB. Two 16-row buffers take 15 KiB. Switching to strips saves 135 KiB of pixel storage relative to one full frame. The choice also requires region submission support and enough throughput to meet the application's refresh target. Those are separate checks. Static execution must remain finite and zero-heap, with explicit storage and build inputs. Establish consumer flash, RAM and stack ceilings against a matched control before implementation.

**Reproducible target profile.** To support [developing with the target in view](../VISION.md#develop-with-the-target-in-view), record the hardware revision, dependencies and toolchain, runtime profile, selected services, adapter, buffering policy, effective capabilities and limits. Use the assembled facts for both the device and its simulated profile. Mark facts that need hardware confirmation. The profile should let another team reproduce a configuration and identify what needs retesting after changing one component.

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

- Do independent integrations need a stable public binary ABI?
- What fidelity should the simulator promise for each target profile?
- Which configurations can each maintainer commit to supporting once conformance evidence is available?

## Deferred and Follow-up Work

Start with composition boundaries and the in-flight shutdown case. Test both a synchronous adapter and a borrowed asynchronous driver through the same Host. Use those results to specify update bounds, executor confinement, error reporting, ownership transitions and whether the same Host instance can restart.

Once the contributors and resource owners are known, specify capability resolution and resource accounting in parallel. Use the resulting contracts to define presets, target profiles and reproducible conformance checks. Derive support commitments from the configurations a maintainer can exercise. Public API spellings, package topology, Static binding representation and the simulator's hardware fidelity remain design choices to settle against the counter and Signal Analyzer.

The source proposal identifies no formal Future Work, Exploration or Spike records for these investigations.

## References

- [GiftUI Vision](../VISION.md) — product direction for adoption, simulation, resource visibility and independent hardware support.
- [GiftUI Principles](../PRINCIPLES.md) — trade-offs around embedded constraints, explicit capabilities, reproducibility and gradual adoption.
- [GiftUI MVP Scope](../iterations/iteration-001-mvp.md#mvp-exit-criteria) — shared-presentation and target-stack validation baseline.
- [ITERATION-004: Backend and Application Integration](../iterations/iteration-004-backend-and-application-integration.md) — existing post-MVP delivery scope; alignment with this rewrite remains separate from proposal review.
- [PROPOSAL-004: GiftUI Capability System](proposal-004-capability-system.md#goals) — motivation for explicit, inspectable capabilities across assembled configurations.
