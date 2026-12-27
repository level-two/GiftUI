---
id: FW-060
feature: external-application-integration
title: Reusable Component Verification
status: captured
authors:
  - codex
created: 2026-12-27
updated: 2026-12-27
source:
  - RFC-013
related_future_work: []
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-060: Reusable Component Verification

## Observation / Opportunity

Independent adapter authors may need the same checks for delayed completion,
partial failure, storage reuse and callbacks after shutdown. The current
design relies on explicit contracts and checks the actual integration.

## Why Deferred

A common framework would impose new dependencies before any two integrations
have shown which checks they can share. An isolated passing fixture cannot
establish what a different linked driver does.

## Potential Value

Start with one repeatable test outside the shipping runtime. Consider each
additional mechanism independently of the others.

## Enablers

| Candidate | Existing basis | Evidence needed to introduce it |
| --- | --- | --- |
| Optional conformance fixtures | Typed transport contracts, recording adapter, controlled completion and failure injection | Two adapters duplicate the same check and a deliberately faulty implementation fails for the expected reason. |
| Shared evidence format or lookup | Target profiles, actual build inputs, owner reports and limitations | Independent tools cannot exchange a concrete result reliably. Demonstrate rejection of evidence for a different build or binding. |
| Targeted runtime diagnostics | Existing failure outcomes, owner lifecycle and resource limits | A real timing or allocation fault evades off-device tests. Measure code, memory and timing costs and verify equivalent behavior with diagnostics disabled. |
| Independent component qualification | Reproducible verification, defined coverage and willing maintainers | Multiple providers need comparable claims and can maintain the checks across versions. Review formal certification separately. |

## Current Non-goals

No trust propagation, mandatory provider, evidence registry, runtime
accountant or supplier certification. No relief from adopted-path checks,
Static evidence or restricted P08 reuse conditions.

## Revisit Triggers

- Independent transport authors reproduce the same lifetime defect with
  separate fixtures or cannot compare results for an actual substitution.
- A field failure requires a device observation unavailable through existing
  contracts, or a recurring qualification cost is measured.

## Disposition

Captured without a milestone. Compare one shared check against the two
existing owner checks before adding a framework or protocol.

## References

- [RFC-013 · Supplier trust boundary](../rfcs/rfc-013-external-application-and-backend-integration.md#supplier-trust-boundary)
- [Q06 review](../reviews/rfc-013/q06/README.md)
