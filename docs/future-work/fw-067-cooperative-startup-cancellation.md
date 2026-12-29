---
id: FW-067
feature: external-application-integration
title: Cooperative Startup Cancellation
status: captured
authors:
  - codex
created: 2026-12-29
updated: 2026-12-29
source:
  - RFC-013
related_future_work:
  - FW-066
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-067: Cooperative Startup Cancellation

## Observation / Opportunity

On 29 December the maintainer chose Q02 option A. When a product decides
to stop during synchronous `start()`, activation can still acquire further
resources. For example, a display registration callback may report a
product event that makes the subsequent input registration unnecessary.

## Why Deferred

The product can request ordinary shutdown immediately after successful
startup and before the first frame. No current integration has demonstrated
a need to skip later activation steps. Cooperative checks cannot interrupt
a blocked driver call. Checking only at return would still incur every
activation cost.

## Potential Value

Skipping remaining work could reduce time and energy spent on a session
that will immediately stop. Existing enablers include explicit startup,
separate preparation and first frame, provisional ownership records,
synchronous cleanup and the active session's shutdown path.

If revisited, identify safe boundaries between participants. Check signal
delivery without reentry, exclusive access on Static, ordering against
publication of `active`, the result when no error occurred and preservation
of a real activation failure. Verify one cleanup through last access.

## Current Non-goals

No product cancellation during `start()`, cancellation token or third
startup outcome in I4. Mandatory containment on activation failure and
ordinary shutdown of an active session remain in scope.

## Revisit Triggers

- On a named target, remaining activation work causes a measured shutdown
  latency or energy budget violation. Separate time in the current call
  from work a cooperative check could actually avoid.
- A product must prevent a specific later activation effect after a stop
  signal even though the operation remains authorized and safe.
- [FW-066](fw-066-asynchronous-host-startup.md) leads to resumable activation.
  Reassess cancellation at the resulting suspension boundaries.

## Disposition

Captured. No delivery commitment.

## References

- [RFC-013 stop intent during startup](../rfcs/rfc-013-external-application-and-backend-integration.md#stop-intent-during-startup)
- [Q02 scenario comparison](../reviews/rfc-013/checkpoint-6/lifecycle.md#остановка-во-время-запуска)
