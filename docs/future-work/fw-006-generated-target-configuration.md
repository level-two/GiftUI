---
id: FW-006
feature: capability-system
title: Generated Target Configuration
status: captured
authors:
  - Yauheni Lychkouski
created: 2026-08-15
updated: 2026-12-29
source:
  - RFC-006
  - ADR-019
  - RFC-013
related_future_work: []
related_explorations: []
related_spikes:
  - SPIKE-002
  - SPIKE-076
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-006: Generated Target Configuration

## Observation / Opportunity

Static firmware targets could describe their selected runtime, capacities,
backend, drivers, device parameters, capability requirements, and policy in a
declarative board or product configuration. A build tool could validate that
description and generate specialized Swift composition, constants, and
diagnostic metadata. It could also pre-resolve capability facts that are fully
known at build time while preserving RFC-006's bounded initialization step for
surface or device facts that become known only on the target.

## Why Deferred

RFC-006 can validate capability ownership and resolution with explicit Swift
composition in the four MVP configurations. Selecting a source format,
generator, SwiftPM integration, schema, or override model now would add a
second configuration system before repeated handwritten composition has shown
its cost or failure modes.

## Potential Value

- Reduce drift between build flags, Swift composition, capacity values, and
  documented target claims.
- Reject invalid firmware combinations earlier and omit unused implementation
  families through generated specialization.
- Reduce device initialization work by pre-resolving build-known capability
  facts without changing normalized results or skipping initialization-known
  compatibility checks.
- Make supported board configurations reproducible and inspectable.

## Current Non-goals

- No YAML, JSON, TOML, DeviceTree, SwiftPM plugin, macro, or code-generation
  contract is added to the MVP.
- RFC-006 does not require generated source or replace explicit target-host
  composition.
- Build-time pre-resolution does not manufacture support, remove required
  negative configuration checks, or replace bounded initialization for facts
  that are not knowable from the build description.

## Revisit Triggers

- Two or more maintained static targets duplicate materially similar
  composition code and a review identifies configuration drift or invalid
  combinations that typed Swift composition does not catch adequately.
- A supported-board matrix requires machine-generated capacities or component
  selection to remain reproducible.
- Measurements show that generated specialization would materially reduce
  firmware RAM, flash, or startup work compared with the maintained explicit
  composition path.
- Repeated measurements show that RFC-006's bounded on-target resolver spends
  material startup time or storage on facts already fixed by static target
  composition.

## Optional dependency analysis

**29 December 2026 · [RFC-013 Q03](../rfcs/rfc-013-external-application-and-backend-integration.md#construction-dependencies).**
If a generator or configuration editor must explain which consumers depend
on a changed resource, derive that information from actual factory inputs
where possible. Keep construction inputs distinct from activation wiring
and individual calls. Preserve owner and backing origins in the integration
evidence. These are the inputs a build tool could use without a second
handwritten graph or a mandatory runtime format.

Revisit when a concrete tool needs that analysis or repeated integration
defects show that typed composition and direct checks miss a specific
dependency. Compare the tool with a focused check on the failing assembly.
An inferred edge cannot prove a live grant, exclusivity or last access.
This proposal adds no generator or device-side topology check to I4.

## Optional UI workload bounds

**29 December 2026 · [RFC-013 Q04](../rfcs/rfc-013-external-application-and-backend-integration.md#ui-requirements-and-conditional-use).**
Component policies, explicit supplier bounds and the bounded inputs to
Assembly Validation allow tools to derive some workload facts independently
of Host Core. [SPIKE-076](../spikes/spike-076-static-requirement-discovery.md)
shows why unknown wrappers and repeated uses need explicit treatment.

Revisit if maintained integrations repeatedly drift from handwritten
bounds or measurements show that preparing known facts on the device
exceeds a target budget. Compare generated and explicit inputs for the
same workloads, including opaque components, conditional uses and missing
evidence. Measure Flash, RAM and preparation work. Preserve runtime
topology ownership and validation. No generator is required for option C.

## Disposition

Captured. Promotion requires triage into an Exploration or Proposal; this item
does not add configuration generation to the MVP.

**26 December 2026.** [RFC-013 Q05](../rfcs/rfc-013-external-application-and-backend-integration.md#configuration-and-support-model)
separates fixed and derived inputs from the complete HostConfiguration.
Composition can compute values through ordinary typed code. The generator,
source format and build integration described here remain optional future
work under the existing triggers. Computing a parameter confers no authority
to bypass Assembly Validation or run a second capability resolution.

## References

- [RFC-006: GiftUI Capability System Architecture](../rfcs/rfc-006-capability-system-architecture.md)
- [SPIKE-002: nRF52840 Capability-Path Resource and Zero-Heap Evidence](../spikes/spike-002-nrf52840-capability-path-resource-evidence.md)
