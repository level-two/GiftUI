---
id: FW-051
feature: external-application-integration
title: Component Reselection Within a Host
status: captured
authors:
  - codex
created: 2026-12-26
updated: 2026-12-26
source:
  - RFC-006
  - RFC-013
related_future_work: []
related_explorations: []
related_spikes:
  - SPIKE-076
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-051: Component Reselection Within a Host

## Observation / Opportunity

An adaptive component might need different implementations in different
states of the same UI to share a scarce hardware resource.

## Why Deferred

Q04 fixes implementation choices at Host assembly. The branch example in
SPIKE-076 is hypothetical. No required product scenario yet needs a change
of implementation within a live Host.

## Potential Value

An application might fit a device budget that no fixed assignment can meet.

## Current Non-goals

No reselection at screen activation, on structural changes or per frame.
No live capability negotiation or change to strict component requirements.

## Revisit Triggers

Reopen when a concrete application on a target cannot satisfy a required
scenario with fixed choices. Record the competing uses, actual resource
limits and a case where changing the implementation would remove the conflict.

## Disposition

Captured without a milestone. The model alone does not trigger reconsideration.

## References

- [RFC-013, Host assembly](../rfcs/rfc-013-external-application-and-backend-integration.md#capabilities-impact)
- [RFC-006, component policy](../rfcs/rfc-006-capability-system-architecture.md#q04-adaptive-and-strict-components)
- [SPIKE-076, branch comparison](../spikes/spike-076-static-requirement-discovery.md#results)
