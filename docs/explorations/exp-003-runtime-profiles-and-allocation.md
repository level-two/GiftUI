---
id: EXP-003
feature: giftui-mvp-architecture
title: Runtime Profiles and Allocation
status: concluded
authors:
  - codex
created: 2026-12-27
updated: 2026-12-27
source:
  - docs/reviews/rfc-013/q06/README.md
related_future_work:
  - FW-037
  - FW-061
  - FW-062
  - FW-063
related_explorations: []
related_spikes:
  - SPIKE-077
  - SPIKE-078
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# EXP-003: Runtime Profiles and Allocation

**Historical comparison.** The current [Static scope](../reviews/rfc-013/q06/static-runtime.md)
supersedes the delivery assumptions in this study. Its examples document
experiments only.

## Questions / Hypotheses

Could an allocator supplied at initialization replace the Static and Dynamic
split? Which consumers need different algorithms, which need different storage,
and which need a verifiable guarantee about the assembled application?

## Scope

The maintainer requested a comparison across roles and project configurations
on 2026-12-27. Three independent reviews covered firmware, application authors
and Host integration. This synthesis uses source revision `1b13bcd5` and
thought experiments. The first review involved no builds. A follow-up at the
maintainer's request used [SPIKE-077](../spikes/spike-077-window-reservation.md)
to test what an integrator can arrange at initialization for a long list.

## Known Constraints

[ADR-006](../adrs/adr-006-shared-semantics-runtime-profiles.md) requires equivalent
observable behavior. [SPEC-013](../specs/spec-013-runtime-profiles.md) names two
implementation modules and prohibits algorithm duplication. Both profiles enforce
logical limits. [SPEC-015](../specs/spec-015-host-configuration.md) fixes four
preset/profile combinations and requires zero heap through Static construction,
operation and teardown. A heap used only during Host construction still fails
that guarantee. Heap use by independent firmware is a separate boundary question
in [Q06.2](../reviews/rfc-013/q06/README.md).

## Candidate Directions

| Candidate | What it buys | What could defeat it |
| --- | --- | --- |
| Keep both profile adapters over the shared core | Preserves current specialization and module boundaries | Equivalent lifecycle code can drift as owners evolve |
| Require an allocator and one physical representation | Simple when all consumers need interchangeable blocks of memory | Existing typed regions, implicit Swift allocations, differing layouts and independent lifetimes |
| Share execution and let each owner supply typed storage | Presets can bind fixed regions, partition an arena or allocate bounded stores at startup | Extra abstractions may increase specialized code size or lose lifetime information |

An allocator can implement the third option. Once a factory has obtained all
required storage, a frame operation may have no reason to retain access to it.

## Evidence Plan

Compare existing owners first. Look for an operation that needs a different
execution order under the same logical limits. Separately try to falsify the
claim that a single allocation interface covers all access and accounting.
The checks below are proposals for distinguishing candidates.

## Findings

### Existing mechanisms

The two [Dynamic](../../Sources/GiftUIRuntimeDynamic/DynamicRuntimeExecutionCoordinator.swift)
and [Static](../../Sources/GiftUIRuntimeStatic/StaticRuntimeExecutionCoordinator.swift)
coordinators have matching admission, opportunity and quiescence control flow.
Visibility, inlining and profile identity differ. [RuntimeProfileStorage](../../Sources/GiftUIRuntimeCore/RuntimeProfileStorage.swift)
already separates resetting an attempt from resetting all storage.
Sharing more forwarding code would still leave the physical owners distinct.

[InteractionState](../../Sources/GiftUIInteraction/InteractionState.swift) already
uses typed stores. The [Static candidate store](../../Sources/GiftUIRuntimeStatic/StaticInteractionStorage.swift)
accepts 1–32 entries. The [Dynamic store](../../Sources/GiftUIRuntimeDynamic/DynamicInteractionStorage.swift)
reserves the supplied capacity and retains the reserve across resets. The
32-entry ceiling belongs to that type. It says nothing about a universal
Static maximum or end-to-end support for 33 actions.

The same pattern appears in [RGB565TileWorkspace](../../Sources/GiftUIRasterCore/RGB565TileWorkspace.swift).
The [Pi](../../Sources/SignalAnalyzerTargetHost/DynamicSignalAnalyzerPiEndpoint.swift)
uses byte and Boolean arrays. The [nRF adapter](../../Sources/SignalAnalyzerTargetHost/StaticSignalAnalyzerNRFTileStorage.swift)
borrows a pixel region and a bit map. A shared raster algorithm accommodates
both layouts. This is a precedent for the approach in a different subsystem.

### Roles and discriminating scenarios

| Role and project | Scenario | What to check |
| --- | --- | --- |
| Maintainer, both macOS presets | Refuse an offer after semantic publication, then request stop during work | Preserve published semantics and prior committed input routing. Release temporary storage once. A whole-arena reset would destroy live state if it shared that arena. |
| Hobbyist or external package author | Start with a preset, replace only the display with a recording adapter | Count manual setup steps. The portable view should need neither a runtime import nor allocator configuration. |
| Raspberry Pi application developer | Run repeated Interaction builds | The [Pi pipeline](../../Sources/SignalAnalyzerTargetHost/DynamicSignalAnalyzerPresentationPipeline.swift) creates a local array and calls `reserveCapacity` in the occurrence adapter. Compare actual allocation traces to injected allocator calls. Source alone gives no allocation count. |
| Firmware integrator, nRF52840 | Start with [four existing C regions](../../firmware/nrf52840/applications/signal-analyzer-static/include/static_host_storage.h) | Profile 39,696 B, capture 19,392 B, raster 2,560 B and coverage 160 B total 61,808 B. Check alignment, overlap and lifetime. This sum covers only those reserves. |
| Commercial RTOS product | Heap at startup, fixed workspaces thereafter, dedicated DMA pool | Fail each acquisition in turn. Unwind acquired resources, then verify the no-growth claim after activation separately from the stronger Static claim. |
| Display vendor | DMA continues reading a borrowed run as the next run reuses the tile | The [current transport](../../Sources/SignalAnalyzerTargetHost/StaticSignalAnalyzerNRFDisplayTarget.swift) requires consumption before return. Complete the read or copy into suitable driver-owned memory before return. Waiting at stop is too late. |
| Existing product with two UI stacks | The old UI lends memory. Startup fails after callback registration or the session stops | Prove last access before returning the loan. A completion needing the blocked event loop cannot drain synchronously on that loop. |
| Configurable dashboard author | The requested capacity is known only at startup | At the store boundary try 32 and 33 slots. For a 33-slot store accept 33 entries, reject entry 34, reset and reuse. Distinguish construction rejection from logical exhaustion. |
| Future keyed list author | Thousands of items, ten visible. Reorder between press and release, then remove and reuse a key | Determine which state survives offscreen, when it retires and how stale actions are rejected. An allocator cannot define those semantics. |
| Future simulator developer | Heap-backed tools run a session with device limits, then reload it | Reproduce the first exhaustion and reject late events from the old session. Separate tool costs from guest costs. Verify target fit on the target build. |

The list and simulator are prospective cases. [SPEC-006](../specs/spec-006-declarative-view-semantics.md)
excludes general keyed collections. [ADR-026](../adrs/adr-026-profile-equivalent-bounded-observable-state.md)
preserves state behavior across representations. [ADR-037](../adrs/adr-037-protocol-canvas-and-scoped-post-layout-drawing.md)
already requires owned Canvas values. Retained drawing closures are therefore
unsuitable as a current justification for a second execution algorithm.

### Follow-up · What is sufficient at initialization?

On 2026-12-27 the maintainer asked whether the Host can stop at sizing and
provisioning. The smallest candidate requirement for the selected integrations is

> Given a specific configuration and declared workload bounds, enable the
> integrator to determine the required reservations and arrange them before
> activation. When a mandatory reservation cannot be established, report the
> affected owner and cause, release partial acquisitions and leave the session
> inactive.

This is a capability to provision up front. It leaves each owner free to use
its existing storage strategy within the agreed guarantees. A stronger promise
of zero allocations after activation would need independent verification.
Static already covers construction as well. A Dynamic Host that obtains a heap
buffer during construction cannot claim Static on the basis of later reuse.

Use the [Q05 sizing order](../rfcs/rfc-013-external-application-and-backend-integration.md#resource-sizing-and-configuration-validation)
and [Q03 assembly boundary](../rfcs/rfc-013-external-application-and-backend-integration.md#assembly-validation)
as working context. Both belong to a draft.

1. **Size.** Application requirements bound the workload. Owners describe the
   storage that can be computed, including capacity, alignment, memory region,
   simultaneous use and lifetime. Keep estimates and unknown costs visible.
   A strict fit claim requires a supported upper bound for every included cost.
2. **Check.** Validate the offered capacity and rights for that assembly.
   A pool shared by alternatives can cover their maximum if access is exclusive.
   Two live consumers need room for both. Validation itself does no allocation
   on behalf of the consumer and makes no live driver calls.
3. **Construct.** Bind the actual grants, including pre-existing reservations.
   Recheck them against the validated inputs. On a short or revoked grant,
   unwind acquisitions after last access. Leave unrelated firmware resources
   alone. The first ordinary frame still runs after activation.

No public allocator protocol, universal planner, new profile or automatic
search for a smaller configuration follows from this candidate.

### Developer experience

These are alternative calls compiled in the isolated probe. The host application's
`exercise` function is the same in all three. This is a row owner example.
GiftUI has no such production list API.

```swift
let plan = try WindowPlan(visible: 10, overscan: 2)

// 1. Use the owner's default. A board preset could supply the bounds too.
try plan.withWindow(exercise)

// 2. Supply an allocation policy once, before the session.
try plan.withWindow(allocate: { count in
    guard count <= 28 else { throw Control.noGrant }
    return Array(repeating: RowSlot(), count: count)
}, exercise)

// 3. Lend initialized storage with a known capacity.
var board = InlineArray<28, RowSlot>(repeating: RowSlot())
try plan.withWindow(in: board.mutableSpan, exercise)
```

| Consumer | Decision the developer needs to make | Feedback that would help |
| --- | --- | --- |
| First application on a supported board | Choose a preset and describe the screen's maximum workload when the preset cannot infer it | Show effective bounds and the owner of any shortage. Avoid asking for allocator internals. |
| Product with a startup budget | Review `plan.bytes` and `plan.alignment`, then grant or refuse the request | Distinguish invalid inputs, an insufficient grant and an allocation refused by the product. |
| Firmware with existing regions | Bind the correct typed region for the session and retain ownership | A 27-slot region fails before entry. Report 28 required, 27 offered and the row owner. |
| Vendor with a private allocator or DMA pool | Configure it on the owning component and provide the relevant limits and access conditions | Identify placement or lifetime conflicts even when total free bytes suffice. |

The callback models an allocation decision. A Swift array may have spare
capacity or copy on mutation. Use the loan route when the physical backing
matters. A preset can hide both choices from the view author.

### Where the bound breaks

The experiment visited 100,000 logical items with 10 visible rows and two
extra rows on either side. Each of two banks holds 14 rows. A disjoint jump
can stage all 14 replacements while preserving the previous 14 until success.
The 28 records occupy 896 payload bytes on the tested Mac. This is a particular
two-bank design, with separate costs for data, rendering and input.

| Change in workload | Can initialization cover it? |
| --- | --- |
| Paged feed of unknown length | Yes for the two banks if materialization stays bounded. Separately bound page caching, prefetch and outstanding requests. |
| A row goes offscreen and later returns | The probe discarded the local edit. A draft restored from the application survived. A requirement to retain every draft needs its own bound or external persistence. |
| All 100,000 rows must retain local state | At an assumed 32 B each, one dense store alone costs 3,200,000 B. Changing allocators cannot remove that demand. The application must specify retention semantics. |
| Variable height, expanded viewport or pinned editor | Derive a defensible maximum, including partial rows and extra retained editors. An average height cannot guarantee fit. The probe refused a fifteenth row and preserved the previous window. |
| Several simultaneous windows or an outgoing screen during transition | Sum concurrent reserves. Two independent identical sessions require 56 slots. Sequential sessions can share 28 only after the previous loan ends. |
| A driver retains a pointer after return | Available space cannot prove last access. Respect the synchronous borrow or provide appropriate independently owned storage and completion behavior. |

Do not silently evict required state, shrink the requested UI or retry with
another profile. [ADR-024](../adrs/adr-024-structurally-owned-observable-reference-state.md)
defines retirement on published structural removal for today's UI. A future
list must explicitly define whether leaving the viewport constitutes removal.

### Host integration experience

On 2026-12-27 the maintainer requested a Host-level comparison including
testing, simulation and GiftUI Try. The question is how much a client must
know about memory to change where a screen runs. Compare the decisions at
the call site, the new code the product maintains, who handles failure and
what remains reusable. This is a walkthrough plus a Swift experiment.
No usability or setup-time measurements were collected.

[PROPOSAL-007](../proposals/proposal-007-external-application-integration.md)
covers the external application and adapter experience.
[ADR-007](../adrs/adr-007-integration-ownership-and-host-composition.md)
keeps platform choices outside portable code. Today's
[HostPresetBootstrap](../../Sources/GiftUIHostConfiguration/HostPresetBootstrap.swift)
has package visibility. Its validation, construction and audit are useful
precedents. The examples below explore an external interface.

#### What changes in client code?

[SPIKE-078](../spikes/spike-078-host-integration.md) compiled the following
three calls from a separate Swift module on macOS. The example reduces Host
to a single raster owner and a synchronous runner. The desktop default and
the explicit configuration produce the same tile geometry here.

```swift
let screen = Screen(initialPixel: 0)
let desktop = HostConfiguration.desktop
var baseline = Replay()
try desktop.run(screen, on: &baseline)

let target = try HostConfiguration(width: 320, rows: 4, rasterLimit: 2560)
var pool = ProductPool()
var custom = Replay()
try target.run(screen, raster: &pool, on: &custom)

var tile = InlineArray<1281, UInt16>(repeating: 42)
var borrowed = Replay()
try target.run(screen, raster: tile.mutableSpan, on: &borrowed)
```

The first caller makes no memory decision. The second supplies a pool with
acquire and release operations and can refuse a request. The third lends a
region and keeps its lifetime valid. Every caller uses the same screen and
replay logic. A supported preset could also hide the runner or bind a loan
from the BSP. The client normally has no reason to type the geometry twice.

**An important failure of the convenient allocator form.** When the product
is itself the runner and owns the pool, Swift rejected the first form below.
The second worked even while another task in the same synchronous loop
requested scratch space from the same pool.

```swift
// Rejected inside mutating Product.run
try config.run(screen, raster: &pool, on: &self)

// Accepted in the same method
var tile = try pool.acquire(pixels: config.pixels)
defer { pool.release(tile) }
try config.run(screen, raster: tile.mutableSpan, on: &self)
```

The conflict comes from overlapping exclusive access to a value and its
property. It does not apply to every allocator design. A product adapter
can confine the allocator access to acquisition and release. A separate
handle with appropriate sharing guarantees could also work. A long-lived
external event loop still needs an explicit last-use and shutdown contract.
A synchronous closure around a session cannot establish that contract by
itself.

#### Which interface serves which project?

| Candidate | Cost for a first screen | What happens when needs change |
| --- | --- | --- |
| Required allocator at every launch | Choose an allocator even when the preset already owns the buffers | Convenient for a single product pool. Existing regions need an adapter. Tests can intercept only requests routed through it. |
| Presets with fixed backing only | Select a preset | Simple on a known board. A different pool, a refusal test or a second session can force a new preset or a change to the integration. |
| Preset or explicit settings plus optional owner bindings | Select the integration. Supply additional bounds only when derivation is insufficient. | Change one binding at the product boundary. The owner must document units, placement, lifetime, failure and release. Avoid an overload for every combination of owners. |

Prefer testing the third option. The two independent choices are what
infrastructure to configure and who provides each required resource.
A custom configuration can use default storage. A preset can accept a loan.
Neither choice alone establishes a runtime profile.

#### Walkthrough by role

The sketches below are **hypothetical**. They show the information crossing
the product boundary. Only the smaller calls above were compiled. The
[Q05 draft](../rfcs/rfc-013-external-application-and-backend-integration.md#configuration-and-support-model)
has one immutable HostConfiguration. Application requirements and live grants
stay separate. A shortcut would perform the same checks as explicit assembly.

```swift
// Supported integration, product-owned model and portable screen
try MacHost.run(analyzer, preset: .dynamic)

// Product checks a fixed budget before acquiring anything
let config = try piScreen.configuration(for: workload, rasterLimit: budget)
let tile = try product.reserveRaster(config.rasterRequirements)
defer { product.returnRaster(tile) }
try piScreen.run(analyzer, configuration: config, raster: tile, on: loop)
```

Here the second call returns only after last use. For a product-driven loop
that returns immediately from start, keep the grant in a session owner
through completed stop. A defer around start alone would return it too soon.

| Integrator and task | Smallest useful change | Feedback or verification |
| --- | --- | --- |
| Hobbyist, first macOS screen | Pick native defaults. Use the existing screen and model. | Inspect the chosen profile and known reserves. Switching to macOS Static needs a compatible build and backing. |
| Indie developer, Raspberry Pi 1 Dynamic | Pick framebuffer and input bindings. Keep preset storage if sufficient. Set an explicit cap for a constrained installation. | Reject a short fixed limit before touching the pool. Recheck a real grant even if sizing passed. |
| Board maintainer, Zephyr on nRF52840 Static | Bind existing firmware regions once inside the board integration. The app supplies its capture storage separately. | Check alignment, overlap, access and lifetime. Keep current Static checks through construction and teardown. No per-view allocator. |
| Commercial product, mixed memory | Bind a startup pool to one owner and a driver-owned DMA region to another. Keep the product arbiter. | Report simultaneous demand. An independently verified no-growth interval is weaker than Static. |
| Vendor or porter, custom hardware | Replace the transport or display using typed options. Provide the required rights, placement and completion behavior. | Revalidate the changed assembly. A synchronous borrowed tile must be consumed or copied before return. |
| Community maintainer, distributing a preset | Package defaults, allowed overrides, required grants and tested revisions. | Reproduce the sample with one override. Preserve the affected checks and disclose unverified combinations. |
| Application author, large feed | Declare bounds for the live window, drafts and pending requests separately. | A short row store and an unsupported retention requirement have different remedies. See SPIKE-077 above. |

#### Testing, simulator and GiftUI Try

```swift
// Deterministic test. Replace dependencies while retaining the same workload.
let test = TestHost(matching: targetSettings, clock: manualClock,
                    input: script, display: recorder, completion: manual)
try test.replay(analyzer, workload: workload)
try test.replay(analyzer, workload: workload, raster: refusingPool)

// Future tooling. Inspect target costs independently of desktop tool costs.
try simulator.preview(analyzer, target: targetSettings, workload: workload)

// Future migration assessment. The first step needs no surface grant.
let report = try migration.assess(legacyScreen, target: targetSettings)
```

- **QA and CI.** For a display substitution check change only the display
  and compare submitted data and release. For deterministic replay also
  control time, input and completion. Start with a pending invalidation,
  permit an ordinary opportunity and withhold completion. Verify that
  submission, buffer return and eligibility for input stay distinct.
  Inject a refused grant separately from registration failure. Check cleanup
  and a fresh run. The test owns its trace. A recording allocator alone
  cannot produce this test.
- **Simulator or IDE preview, prospective [FW-022](../future-work/fw-022-contract-accurate-embedded-target-simulator.md).**
  Select the device settings and application bounds. Recompute and validate
  the modeled assembly with virtual bindings. Display the guest budget,
  unknown driver costs and tool memory separately. For a 2,559 B guest limit
  the modeled 2,560 B tile must fail even on a large desktop heap. Reload
  retires the old bindings before reuse. Physical DMA, ABI and target fit
  remain unverified.
- **GiftUI Try, prospective [FW-045](../future-work/fw-045-frontend-neutral-migration-platform.md).**
  For a hand-authored replacement screen, a generic or recording integration
  can already serve as the design target. For an imported screen, identify
  the source version and classify each relevant use as native, approximate,
  opaque or unsupported. For example, a mapped label says nothing about an
  opaque custom chart's input behavior or cost. Block a fidelity claim when
  evidence is missing. Require no device lease for an offline comparison.
- **Product integrator trying one live screen.** Pause legacy writes and
  input, establish exclusive surface rights and loan a region for the trial.
  Keep product services running. On failed startup unwind only acquired
  effects. On stop wait for last reads and writes, retire old input routes,
  then return control. If the old stack cannot relinquish the surface, stay
  offscreen. Two simultaneously resident stacks still contribute to peak
  RAM. Sharing a pool does not establish a safe handover.

#### What a developer should learn from failure

| Stage | Example | Developer action |
| --- | --- | --- |
| Configuration | Raster needs 2,560 B, fixed limit 2,559 B | Review the explicit cap or select a different supported geometry. No automatic retry. |
| Provision | Product refused a valid 1,280-pixel request | Inspect pool policy and outstanding loans. Keep the product cause. |
| Binding | Raster grant contains 1,279 of 1,280 required pixels | Return the acquired grant once, fix the binding and rerun. |
| Evidence | Driver-private RAM unknown | Obtain a bound before claiming strict fit. Do not report a proven shortage. |
| Activation or retirement | Registration failed or the previous owner can still write | Preserve the first failure and withhold reuse until access ends. |

The first three rows have local controls in SPIKE-078. The other rows are
review cases. None establishes a new production failure taxonomy.
For [I4-AC-003 and I4-AC-005](../iterations/iteration-004-backend-and-application-integration.md#success-criteria-and-validation)
compare manual steps and maintained files per actual target, including
package setup, generated inputs and board glue. Count changes to portable
code, overrides and new adapters separately. A short launch line can hide
a large integration burden.

## Remaining Unknowns

The strongest challenge to preallocation is a large gap between peak allowed
state and typical live state across many sessions. Compare eager and incremental
bounded provisioning at equal limits. Record peak and idle RAM, first-use
latency, allocation failures and the point at which capacity is guaranteed.
An incremental store that fails midway through publication changes the risk
even if its steady-state memory use is lower.

For a shared coordinator, compare matched macOS traces with partial mutation,
refusal, quiescence and cleanup. The original comparison included four compatibility checks.
[I4 revision 15](../iterations/iteration-004-backend-and-application-integration.md#static-target-migration)
withdrew that delivery requirement.
Check actual ARMv6 and Embedded specializations for stack, flash, heap paths and
timing. Include bridges and the driver in the claims that depend on them.

## Disposition

Concluded the scenario review without promotion. No examined workload required
an independent Dynamic execution cycle. Prefer testing shared execution with
owner-specific storage and optional local allocators. Keep both guarantee sets
visible during comparison. The evidence does not establish a performance win
or justify removing either module.

The follow-up supports testing initialization-time provisioning with current
owners. It leaves list semantics, exact public API and universal storage
generalization open. [SPIKE-077](../spikes/spike-077-window-reservation.md)
establishes local feasibility on macOS only.

[PROPOSAL-007](../proposals/proposal-007-external-application-integration.md)
excludes replacing the Static runtime. I4-06 retains the integration guarantee
question. Replacing the profiles would require separate scope and architecture
review and corresponding contract updates.

The [Host walkthrough](#host-integration-experience) and
[SPIKE-078](../spikes/spike-078-host-integration.md) support keeping a
simple preset route and testing optional owner-specific grants. The
allocator need only be accessible while its services are required.
External loop integration and shared resource retirement need further
evidence. The study leaves Q06 open.

## Revisit Triggers

- A real product loop must keep using its allocator during UI work, or a
  reusable Host API is ready for an external setup and substitution check.

- A supported owner cannot express a required lifetime or capacity through
  the shared execution path without copying an algorithm.
- Matched target builds show a material cost of sharing, or a proposed change
  to the profile modules needs evidence of equivalent behavior.
- A real workload requires more live state than can be reserved at startup.

## Deferred and Follow-up Work

On 27 December 2026 the maintainer selected preset defaults and
[mandatory reservations before activation](../rfcs/rfc-013-external-application-and-backend-integration.md#mandatory-reservations-before-activation)
for draft RFC-013. The [Q06 review](../reviews/rfc-013/q06/README.md#минимум-для-базовых-пресетов)
records the choice separately from this investigation. The following opportunities remain separate.

- [FW-061](../future-work/fw-061-preset-storage-overrides.md) asks when a
  product needs to override a storage source directly on a preset. Current
  integrations can already require specific loans and access rights.
- [FW-062](../future-work/fw-062-bounded-runtime-allocation.md) asks when
  controlling allocation after activation has a demonstrated benefit.
  Existing profile guarantees and owner limits still apply.

- [FW-063](../future-work/fw-063-additional-runtime-profile.md) retains the
  question of a second runtime when a named workload justifies it.

## References

- [Q03 resource provision](../reviews/rfc-013/q03/resource-provision.md) and
  [Q06 review](../reviews/rfc-013/q06/README.md) provide draft Host context.
- [FW-037](../future-work/fw-037-core-wide-storage-ownership-generalization.md)
  retains broader ownership questions.
- [Simulator fidelity](../future-work/fw-022-contract-accurate-embedded-target-simulator.md)
  and [independent lifetimes](../future-work/fw-047-independent-host-and-application-lifetimes.md)
  describe related future scenarios.
