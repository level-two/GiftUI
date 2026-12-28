---
id: FW-065
feature: external-application-integration
title: Secondary Frame Failures
status: captured
authors:
  - codex
created: 2026-12-28
updated: 2026-12-28
source:
  - RFC-013
  - RFC-005
related_future_work: []
related_explorations: []
related_spikes: []
supersedes: []
superseded_by: []
promoted_to: []
target_milestone: null
---

# FW-065: Secondary Frame Failures

## Observation / Opportunity

R6-03 considers a transport fault followed by a producer violation during
the same offer. On 28 December the maintainer revised Q01.4 to report
the first detected failure and the final safe disposition. The previous
design collected all causes in detection order with two slots by default.

## Why Deferred

The scenario requires all protective actions. No reproducible integration
case has shown that the caller needs a collection. A guaranteed list would
need a justified bound, storage through finalization and overflow semantics.

## Potential Value

Additional causes could explain why a seemingly local failure led to
session shutdown. Existing enablers include synchronous offer correlation,
owner-retained errors, phase and origin, health and optional diagnostics.
Compare an optional trace with a bounded public result on the affected target.

## Current Non-goals

No collection, configurable capacity, new validation rule or change to
containment, handoff, health accounting or policy routing in I4.

## Revisit Triggers

- A reproducible failure on a named integration shows that the first cause,
  final disposition and available diagnostics leave a material ambiguity
  in diagnosis or a permitted client decision. Identify the missing cause
  and demonstrate how it resolves that ambiguity before choosing storage.

## Disposition

Captured. No design or delivery commitment.

## References

- [Q01.4 decision and prior rationale](../reviews/rfc-013/checkpoint-6/lifecycle.md#q014--совмещённые-ошибки)
- [RFC-013 failure cases](../rfcs/rfc-013-external-application-and-backend-integration.md#failure-case-disposition-for-public-review)
- [RFC-005 public outcomes](../rfcs/rfc-005-failure-diagnostics-propagation.md#bounded-public-execution-and-failure-outcomes)
