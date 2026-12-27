---
id: SPIKE-078
feature: giftui-mvp-architecture
title: Host Integration Call Sites and Allocator Access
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

# SPIKE-078: Host Integration Call Sites and Allocator Access

## Target Questions

- Can one separately compiled client use defaults, a typed allocator or a
  borrowed tile without changing its screen or replay code?
- Can it distinguish a fixed limit, a refused allocation and a short grant?
- Can the product driving a synchronous session also use its own allocator?

## Bounds / Stop Conditions

Stop after native debug and optimized controls, plus one compile rejection.
Model one 320 × 4 RGB565 raster tile. Use a scalar screen, a synchronous
runner and an array-backed test pool. No production imports, board access,
resource framework or integration API changes.

## Method

The [model](../../experiments/spike-078-host-integration/Host.swift) exports
a minimal configuration, a tile allocator and a runner. All routes reach the
same loan operation. The [client](../../experiments/spike-078-host-integration/main.swift)
records the last pixel of a uniform tile after each scripted toggle. It also
acts as a product that requires eight scratch pixels from its pool during UI
work. The pool caches one returned array and can deliberately offer a stale
size. The client compiled with `OVERLAP` replaces only the handoff in
`Product.run`. It passes both its pool property and the whole product by
exclusive mutable access in one call.

## Reproduction

Source base `1b13bcd5` plus these disposable files. Apple Swift 6.4 release,
Swift 6 mode on arm64 macOS, with Lifetimes and LifetimeDependence. Run the
[script](../../experiments/spike-078-host-integration/run.sh) from the root.

```sh
bash experiments/spike-078-host-integration/run.sh
```

## Results

Both `-Onone` and `-O` passed the following preconditions.

| Input | Observation |
| --- | --- |
| Default, pool and loan, toggles false / true / true | No submission at entry. Samples 0, 65535, 0. One pool acquisition and release on the pool route. The spare 1,281st pixel of the loan stayed unchanged. |
| Fixed limit 2,559 B for 2,560 B | Rejected before the allocator. Zero width and overflow in either multiplication also rejected. |
| Refusing pool, short loan and stale pool grant | No runner entry. Refusal preserved the injected cause with no release. Both short buffers reported 1,280 required and 1,279 offered. Short acquired buffer returned exactly once. |
| Runner throws immediately after entry | Preserved the runner error and returned the acquired tile once without a submission. Fresh runs reused the pool and the separate caller loan. |
| Product obtains tile first and lends it during drive | Second request for eight pixels succeeded while the tile was live. Two requests and two returns. |

The `-Onone -D OVERLAP` negative control produced the expected diagnostic
`overlapping accesses to 'self.pool'`. This concerns a particular value type
and synchronous call shape. A disjoint allocator and runner worked. A shared
allocator with independent access semantics would need its own checks.

## Limitations

This tests Swift call sites, checked arithmetic, synchronous access and
cleanup. It does not implement a GiftUI Host, real startup, an input system,
rasterization, physical transfer, a simulator or migration tooling. The
runner error occurs after entry. Failed device registration, late callbacks
and stop during DMA remain untested. Array capacity, copy-on-write and
implicit allocations are outside the counts. No zero-heap, memory fit,
physical allocator failure, user study or cross-target claim follows.

## Disposition

Completed. Compare an optional owner allocator and an independent loan in the
parent. Revisit with a real externally driven product loop before selecting
how long construction may borrow an allocator. No production adoption.

## References

- [EXP-003, Host integration](../explorations/exp-003-runtime-profiles-and-allocation.md#host-integration-experience)
- [ADR-007](../adrs/adr-007-integration-ownership-and-host-composition.md)
