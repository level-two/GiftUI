---
id: FW-066
feature: external-application-integration
title: Asynchronous Host Startup
status: captured
authors:
  - codex
created: 2026-12-29
updated: 2026-12-29
source:
  - RFC-013
related_future_work:
  - FW-067
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-066: Asynchronous Host Startup

## Observation / Opportunity

The 29 December Q02 decision lets the product or runner call synchronous
`start()` on the authorized context. Two independent needs could arise.
A caller might need to request activation from another context. Activation
itself might need to yield so that a required dependency can make progress.

## Why Deferred

The product can schedule the call on its existing executor. Platform
owners can complete slow setup and asynchronous probes before activation.
Queuing a request alone does not shorten a blocking activation.

## Potential Value

A separate request could deliver authorization and the result across
contexts. Resumable activation could let a shared loop deliver a required
completion. The existing separation of preparation, activation and the
first frame provides boundaries for testing either change. Preserve one
session owner, early signals and the record of partial effects through
cleanup. Account for any pending request or continuation in Static storage.

## Current Non-goals

No Host request queue, additional notification reason or resumable startup
in I4. [FW-067](fw-067-cooperative-startup-cancellation.md) separately
tracks cooperative cancellation. [Q02](../rfcs/rfc-013-external-application-and-backend-integration.md#public-lifecycle-entry)
defines the draft response to nested public calls during startup.

## Revisit Triggers

- A named integration cannot dispatch `start()` to its authorized owner
  and return the result through the product's existing execution path.
  Identify the missing delivery or lifetime guarantee.
- A required activation step depends on the same blocked executor and
  cannot move into platform preparation. Reproduce the dependency and
  identify where execution must yield before designing a continuation.

## Disposition

Captured. Reassess only the mechanism implicated by the observed constraint.

## References

- [RFC-013 startup authority](../rfcs/rfc-013-external-application-and-backend-integration.md#startup-authority-and-service)
- [Q02 alternatives and scenarios](../reviews/rfc-013/checkpoint-6/lifecycle.md#запуск-под-контролем-продукта)
