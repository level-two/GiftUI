---
id: FW-056
feature: external-application-integration
title: Reusable Composition Inputs
status: captured
authors:
  - codex
created: 2026-12-27
updated: 2026-12-30
source:
  - RFC-013
related_future_work:
  - FW-069
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-056: Reusable Composition Inputs

## Observation / Opportunity

A tool might need to replay a product's choices without running the
original composition code. A preset default, an explicit fixed limit
and automatic sizing can all yield 2,560 bytes today and diverge after
a preset or workload change. The effective value alone loses that choice.

## Why Deferred

Typed settings and product source preserve the choice for current consumers.
A second model would introduce synchronization work and possible Static
storage costs before an independent consumer needs it.

## Potential Value

Evaluate three needs independently. A portable HostConfigurationDescriptor
could preserve intent across tools. A shared evaluator could reduce drift
between implementations of the same rule. Per-field provenance could
explain results that existing owner diagnostics cannot reconstruct.

## Enablers

Keep typed choices distinct from the immutable result, A3 rules with
parameter owners and the same composition path for presets and explicit
assembly. Retain the build inputs, overrides and relevant device facts
needed for reproduction. Preserve the construction audit independently.

## Current Non-goals

No required schema, general inheritance mode, runtime metadata, access to
private settings or extra capability resolution. A saved request cannot
convey live grants or a validation verdict.

## Revisit Triggers

- An independent tool must replay the original choices without product code.
- Two consumers demonstrably disagree when applying the same sizing rule.
- An upgrade regression cannot be explained from the recorded inputs and
  owner reports without tracing a particular derivation.

## Checked inputs across calls

**29 December 2026 · [Q03 option A](../reviews/rfc-013/q03/conclusion.md#единая-операция-сборки).**
Replaying settings and retaining verified inputs are separate needs. The
[public assembly operation](../rfcs/rfc-013-external-application-and-backend-integration.md#public-assembly-operation)
keeps verified inputs internal. An inactive assembly covers delayed startup.
On 30 December the maintainer deferred independent inspection for planning
to [FW-069](fw-069-capability-inspection.md).

Revisit a typed handoff only if a concrete integration must validate now,
cannot yet construct the participants, and repeating validation later
would violate a measured budget or a required integration constraint.
Use the existing separation of pure checks, the checked projection and
owner verification to test that case. Account for retained bytes, loans,
abandonment and revocation between calls. A report alone grants no access.

## Disposition

Captured without a milestone. Test the smallest affected use with the
preset upgrade case before choosing a representation. Measure peak Static
storage and linked cost if it would reach firmware.

## References

- [RFC-013 · Composition inputs and effective configuration](../rfcs/rfc-013-external-application-and-backend-integration.md#composition-inputs-and-effective-configuration)
- [Q05 · Upgrade example](../reviews/rfc-013/q05/README.md#что-теряется-при-сохранении-только-результата)
