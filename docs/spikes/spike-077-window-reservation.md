---
id: SPIKE-077
feature: giftui-mvp-architecture
title: Window Reservation at Initialization
status: completed
authors:
  - codex
created: 2026-12-27
updated: 2026-12-27
source:
  - EXP-003
related_future_work: []
related_explorations:
  - EXP-003
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# SPIKE-077: Window Reservation at Initialization

## Target Questions

- Can one client exercise the same bounded row state with a default, a
  one-time allocation callback and a pre-existing typed buffer?
- Which edits and bindings survive movement, rejection and reuse?
- Can the owner reject a short grant before entering the session?

## Bounds / Stop Conditions

Stop after the three routes and negative controls under two optimization modes
on macOS arm64. Use a standalone window model with 100,000 generated items,
10 visible rows and two extra rows at each end. No GiftUI product changes,
target execution, general allocator, device simulation or full list.

## Method

Compile a [window owner](../../experiments/spike-077-window-reservation/Window.swift)
and a separate [client](../../experiments/spike-077-window-reservation/main.swift).
Compute checked storage bounds before construction. Pass a nonescaping window
to the client, with two banks of initialized slots. Each slot contains four
machine integers for key, incarnation, binding generation and sample value.
Build a candidate in the inactive bank. Match key and incarnation against the
old bank. Switch banks only after successful derivation. The bounded linear
search makes update work quadratic in window width in the worst case.

## Reproduction

Repository base `1b13bcd5` plus these disposable sources. Local Apple Swift 6.4
release, arm64 macOS, Swift 6 mode, Lifetimes and LifetimeDependence enabled.
Run the [script](../../experiments/spike-077-window-reservation/run.sh) from the
repository root. It builds temporary artifacts under `.build` and removes them.

```sh
bash experiments/spike-077-window-reservation/run.sh
```

## Results

Both `-Onone` and `-O` passed the same preconditions.

| Control | Result |
| --- | --- |
| Sizing | 28 slots × 32 B stride = 896 B row payload, 8 B alignment |
| Default array, supplied array factory, borrowed inline array | Each traversed 99,987 overlapping windows plus jumps. The supplied factory was called once. |
| Edit on key 3 | Preserved during overlap, lost after leaving and returning, restored on a later return from a separate application dictionary |
| Reversal, replacement and removal | Old index acquired a different binding. Key 3 kept its binding after moving, then got fresh bindings on incarnation change and after removal and reinsertion. |
| Abort at offset 12, duplicate key, 15-row request | Rejected before bank swap. Previous sample and binding survived. |
| 27-slot buffer and factory refusal | Both failed before session entry. Shortage carried required and offered counts. |
| Invalid and overflowing arithmetic | Zero visible rows, negative extra rows and three overflow inputs rejected |

## Limitations

Payload excludes stack, metadata, array overhead, application data, layout,
text, input, display and allocations outside the explicit callback. The test
counts callback requests only. No heap instrumentation or zero-heap evidence.
Factory refusal was injected. Physical allocation failure of Swift Array
was not tested. No time, flash or RAM fit measurement.

Bindings are comparison tokens within a session. No hit testing, actual pointer
dispatch, post-publication offer refusal, asynchronous loans or teardown are
modeled. The two banks require no retained offscreen state. Swift 6.4 host
compilation does not establish Embedded support or adopt an I5 storage choice.

## Disposition

Completed. The bounded example supports all three provisioning routes.
Lifetime and retention requirements determine what the bound covers. No
production API or profile change follows.

## References

- [EXP-003](../explorations/exp-003-runtime-profiles-and-allocation.md), parent review.
- [ADR-033](../adrs/adr-033-bounded-application-actions-and-model-target-dispatch.md),
  actual action validation requirements beyond the token comparison.
