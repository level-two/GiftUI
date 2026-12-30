---
id: FW-055
feature: external-application-integration
title: Configuration Identity and Correlation
status: captured
authors:
  - codex
created: 2026-12-26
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

# FW-055: Configuration Identity and Correlation

## Observation / Opportunity

QA, a hardware lab or product support may receive a device trace without
its test report. One firmware build can run with different bindings. Two
units with the same configuration can return different probe results.
Which evidence lets the recipient recover the relevant assembly and run?

## Why Deferred

The Q05 review found that a report can carry the actual target profile
and observations together. The current Host needs no configuration ID
or label. Equality of effective settings alone cannot establish equal
builds, active grants or support coverage.

## Potential Value

Let a consumer locate the right records from a compact diagnostic.
First try existing build and run references outside Host. If insufficient,
compare an integrator-supplied reference with a fingerprint of selected
profile facts. Specify what a match means for that consumer and how to
report ambiguity, missing inputs and changes in the comparison rules.

## Enablers

- Keep selected components, effective settings and limits available through
  the reproducible target profile. Preserve preset overrides or custom
  assembly inputs and the revisions actually linked in build records.
- Keep workload, device and session observations distinguishable from the
  configured inputs. A supplier can identify its implementation without
  exposing private settings. These facts can stay with their existing owners.

## Current Non-goals

No reserved Host field, canonical serialization, registry, on-device
fingerprinting, validation cache or automatic transfer of evidence.

## Revisit Triggers

- A lab or support team demonstrates a trace that matches multiple
  assemblies despite the available build and run records.
- Repeated manual matching causes measured triage delays or incorrect
  attribution across releases or devices.

## Disposition

Captured without a milestone. Reproduce the ambiguity with two assemblies
and one detached result before proposing any Host contract.

## References

- [RFC-013 · Support claims and responsibilities](../rfcs/rfc-013-external-application-and-backend-integration.md#support-claims-and-responsibilities)
- [Q05 · Configuration identity](../reviews/rfc-013/q05/README.md#без-configuration-id)
- [C14 · Target profile and evidence](../reviews/rfc-013/checkpoint-3/contracts.md#c14)
