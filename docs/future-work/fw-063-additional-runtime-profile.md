---
id: FW-063
feature: giftui-mvp-architecture
title: Additional Runtime Profile
status: captured
authors:
  - codex
created: 2026-12-27
updated: 2026-12-27
source:
  - RFC-013
  - RFC-002
related_future_work:
  - FW-062
related_explorations:
  - EXP-003
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-063: Additional Runtime Profile

## Observation / Opportunity

On 27 December 2026 the maintainer chose a single Static runtime for the
next Host. A future product may need
a supported heap-backed runtime again, for example when it cannot reserve
the maximum live state up front across concurrent sessions.

## Why Deferred

[EXP-003](../explorations/exp-003-runtime-profiles-and-allocation.md)
found no scenario requiring a second execution algorithm. Carrying two
profiles through the Host redesign adds setup variants, storage adapters
and a compatibility obligation. The study did not measure a speed or
memory advantage for either profile.

## Potential Value

Compare real workloads with equivalent UI semantics and logical limits.
Measure peak and idle RAM, flash, stack, startup and first-use latency.
Specify when capacity becomes guaranteed and what happens on exhaustion.

## Enablers

Keep portable UI independent of backing, preserve owner-specific capacity
and lifetime facts and retain deterministic workload and failure traces.
A future comparison can use the Static trace as a control. No dormant
profile switch, second coordinator or common allocator is needed today.

## Current Non-goals

No compatibility release, automatic fallback, renewal of old test waivers
or implementation work. External fixed buffers can serve Static today.
[FW-062](fw-062-bounded-runtime-allocation.md) covers allocation policy
within a permitted profile. It cannot authorize heap use on Static.

## Revisit Triggers

- A named workload cannot fit with bounded reuse or supplied storage and
  a heap-backed realization has a credible, measurable advantage.
- A required integration cannot meet the Static allocation contract after
  isolating platform costs. Reassess the requirement with the maintainer.
  A blocked reference target remains blocked until explicitly resolved.

## Disposition

Captured without a milestone. Reassess the smallest owner-level change
first. A distinct profile requires separate scope and architecture review,
including lifecycle, refusal, cleanup and equivalent observable behavior.
Assess earlier code and unresolved tests against the new contracts
before reuse. No automatic reinstatement follows from a trigger.

## References

- [RFC-013 · Static runtime scope](../rfcs/rfc-013-external-application-and-backend-integration.md#static-runtime-scope)
- [RFC-002 · Static integration](../rfcs/rfc-002-giftui-mvp-layered-architecture.md#static-integration)
- [Profile transition and evidence gaps](../reviews/rfc-013/q06/static-runtime.md)
