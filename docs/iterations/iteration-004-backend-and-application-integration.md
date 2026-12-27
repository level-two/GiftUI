---
id: ITERATION-004
title: Backend and Application Integration
status: approved
revision: 16
approved_revision: 16
created: 2026-10-09
updated: 2026-12-27
features:
  - external-application-integration
  - giftui-mvp-architecture
  - signal-analyzer
  - observable-reference-state
approval: "Revision 16, 2026-12-27. Eugene approved option C for EI-003 and I4-AC-003. See Revision and Approval History."
related_future_work:
  - FW-036
  - FW-037
  - FW-038
  - FW-041
  - FW-042
closure: null
---

# ITERATION-004: Backend and Application Integration

## Goal

Enable application and adapter authors to integrate GiftUI through public
products. Verify external access from a clean package, replace the display
through the same assembly and migrate Signal Analyzer on all three Static configurations.
Design ownership, lifetime and Static guarantees around the selected participants.

## Delivery Waves and Priorities

| Wave | Required work | Exit |
| --- | --- | --- |
| W0 — Preparation | I4-11 removal, I4-04 retained baseline and I4-05 toolchain check | I4-AC-014 before Host implementation. Identify compatibility blockers under I4-AC-006. |
| W1 — Contracts | I4-01–03 package and integration design, I4-06 guarantees and I4-08 failure boundary | I4-AC-007/009, required architecture decisions, approved owner contracts and ready plans before implementation. Design can overlap W0. |
| W2 — Public integration | I4-01–03 public consumer and recording adapter | Verify public access, supported assembly and adapter substitution under I4-AC-001–004. |
| W3 — Analyzer | I4-03 migration and I4-04 qualification | Complete Analyzer P09–P12, I4-AC-001–004 and I4-AC-012 before cutover. |
| W4 — Conformance and documentation | I4-04 measurements, guides and evidence | I4-AC-005 and final dispositions for all active criteria before human closure. |

W0 removal, required contract decisions and adoption checks are P0 prerequisites
for their named dependencies. Other delivery is P1. A tooling issue blocks
only the affected route. No iteration activation or implementation follows
from scope approval.

## Preparation before Host implementation

**I4-11 · P0 · Scheduled, pending execution.** P08 is closed without a
conformance claim. Remove its artifacts from the working tree. Git history
is sufficient. Do not port the old architecture, recreate its test corpus,
certify its images or require a replacement application.

- Delete Counter, its Host and pipeline, scenarios, fixtures, generated inputs,
  build targets, runner branches, checks, scripts, reports and evidence.
  Remove obsolete package, CI, validation and documentation references.
- Remove scoped storage and its dedicated infrastructure, including the
  old ownership, lifetime and Static proof machinery, plans and criteria.
  Delete the S1–S3 register, its evidence and associated workflow. No residual inventory,
  equivalence study or evidence migration is due.
- Retire the corresponding contract material through its owners. Address
  RFC-015, ADR-039–041, affected parts of RFC-014, SPEC-011/013/015 and
  related plans, references and registry entries. Remove dedicated artifacts
  and obsolete clauses in shared documents. Obtain the required decisions
  before changing accepted ADRs or approved Specifications.
- Check actual consumers before deleting shared code. Keep unrelated Runtime,
  model access, Analyzer and adapter functionality. Resolve any surviving
  dependency within this preparation step. Disabled tests, compatibility
  shims retaining the removed infrastructure and copied archives do not
  complete the step.

The new design and its verification belong to I4-06 and the relevant
owners. The [iteration-3 closure](iteration-003-review/closeout-2026-11-08/iteration-3-closure-approval-2026-11-11.md)
stands. Its historical outcomes do not impose a new implementation sequence.

## Included Scope

| Item | Source / feature | Intended outcome | Lifecycle routing |
| --- | --- | --- | --- |
| I4-01 — Focused packages | Approved transfer of I3-01; FW-016 | External consumers select framework/runtime, rendering and required platform/display components without analyzer internals or repository-wide source lists | Review ADR-008/SPEC-002 and current cost/ownership handoff; approve affected topology/access decisions before extraction |
| I4-02 — Reusable backend and platform components | Approved transfer of I3-02; EXP-002 / PROPOSAL-007 | Reusable raster/session construction, validation and narrow adapter contracts; one external recording adapter uses the same supported assembly path | RFC-013, accepted downstream ADRs and approved SPEC-009/012/014 amendments as required; no mandatory new core module |
| I4-03 — Simpler external application integration | Approved transfer of I3-03; FW-030 / PROPOSAL-007 | Reusable hosts encapsulate framework assembly/lifecycle for external clients and Signal Analyzer; clients supply application behavior/services/resources/configuration; migrate bespoke analyzer wiring; portable presentation imports GiftUI alone | Public assembly/lifetime/build contracts and ready Spec plans before implementation |
| I4-04 — Compatibility and author documentation | Approved transfer/renewal of IT-AC-004/005 | Preserve runtime derivation and iteration-3 efficiency; reproducible quick start, adapter and migration guides | Final owner conformance, measured paired artifacts and separate criterion dispositions |
| I4-05 — Integration toolchain compatibility | FW-036; revision 12 | Verify approved Swift 6.4 and paired SDK/build tooling for supported external consumer routes; record concrete incompatibilities and the minimum remedy | Reuse qualified comparisons; no broad upgrade survey. Further compiler/pin changes require separate approval and fresh affected evidence |
| I4-06 — Integration guarantees | RFC-013 Q06 / PROPOSAL-007 | Redesign ownership, borrowing, lifetime, release and Static guarantees for the selected Host integrations. Define how each claim will be checked. | Approve affected contracts before implementation. Broader research remains in FW-037. |
| I4-08 — Public host failure boundary | FW-041 F-01–06; revision 12 | Classify findings against the supported host API; review framework containment, client business failures and host lifecycle only where needed by public integration and Analyzer; produce affected contract and migration/validation map | Review/proposal through RFC-013 and required ADR/Spec gates; unrelated failure-system redesign remains FW-041 |
| I4-11 — Remove obsolete integration infrastructure | Maintainer decision, revision 14 | Complete [preparation](#preparation-before-host-implementation) before implementing Host | I4-AC-014 and normal owner approvals for affected contracts |

## Delivery Order and Gates

1. Use the existing [iteration-3 handoff](iteration-003-review/closeout-2026-11-08/README.md)
   for retained framework and Analyzer dependencies. Record applicable limits,
   unresolved failures, source and artifact identities. Verify approved Swift
   6.4 and paired SDKs on supported builds. Reuse relevant P07 checks. Any
   further toolchain upgrade requires separate approval.
2. Complete W0 preparation. In parallel, review the public package graph,
   assembly, failure boundary and the guarantees of each selected integration.
   Define who owns each resource, who can access it, the last permitted
   access and behavior on refusal, partial startup and stop. Define the scope
   of Static allocation and resource guarantees, including bridges and drivers,
   and evidence for the actual builds. Approve contracts before dependent work.
3. After I4-AC-014 and the applicable lifecycle gates, implement the public
   path. Compile portable presentation from a separately named clean package
   using documented inputs. Substitute only the recording display through
   the same assembly. No second application is a delivery prerequisite.
4. Migrate Signal Analyzer directly to that path. Keep capture and domain
   services in the application. Review actual dispatcher factories, runtime
   bindings and target builds. Qualify the Static Pi path as described
   below. Remove bespoke Analyzer wiring after equivalent
   validation. Compare final behavior, resource costs and sustained operation
   against the identified Analyzer baseline. Complete the [Analyzer transfer](iteration-003-review/analyzer-delivery-transfer.md#acceptance-transfer-map)
   for IT-AC-004–010, including connected evidence required for cutover.
5. Deliver guides and final dispositions. Use current observation contracts.
   I4-09/10 and I4-AC-010/011 remain with [ITERATION-005](iteration-005-authoring-and-storage-assessment.md).

### Static target migration

Revision 15 replaces the profile matrix in earlier transfers, including
the [Analyzer transfer](iteration-003-review/analyzer-delivery-transfer.md).
I4-03 withdraws the revision 13 binding repair and its four comparison
checks. They receive no conformance credit. Keep the shared bounded
traversal and T6.3 caller review from SPEC-006, plus independent lifecycle,
refusal, cleanup and semantic checks on each Static target.

Port the Pi 1 entry, storage, rendering and input path under I4-02/03.
I4-01 and I4-04 verify the actual dependency graph, build flags, runner
and CI coverage. I4-06 covers allocation, lifetime and last use. The
[transition review](../reviews/rfc-013/q06/static-runtime.md) identifies
owner amendments and evidence needed before adoption. Apply I4-AC-003 to
the supported Static integration. I4-11 checks removal against the pre-port
baseline. The Pi Static route remains mandatory for migration and final evidence.

## Contract Cleanup after ITERATION-003

Assess the following only where needed for the retained integrations.

| Finding / source | Focused scope and candidate outcome | Existing allocation |
| --- | --- | --- |
| CC-01 / [FW-037](../future-work/fw-037-core-wide-storage-ownership-generalization.md#concrete-contract-cleanup-findings--2026-10-31) | Reconcile overlapping limits/audit/profile-validation inputs; assess one authoritative checked representation after raw validation, with fewer independently supplied facts and consistency joins | I4-06 boundary assessment; I4-03 assembly; I4-AC-003/004/007 |
| CC-02 / FW-037 | Reduce semantic traversal's adapter-visible bookkeeping and forwarding; keep shared control/failure state with its owner and retain concrete storage/lifetime enforcement | I4-06 assessment; applicable I4-01/03 owner plans; I4-AC-004/007 |
| CC-04 / FW-037 | Confine incomplete resource descriptors to genuine input boundaries; assess complete owner-specific internal values instead of repeatedly propagating optional facts | I4-06 assessment; I4-03 assembly; I4-AC-003/004/007 |

For CC-01, CC-02 and CC-04 record the dependency, owner and disposition.
Compare the affected inputs, forwarding, validation costs and target resources
before and after any adopted simplification. Verify failure order, state,
actions, pixels and cleanup for retained consumers. Route ownership or API
changes through their owners. Broader research remains in FW-037/038.

## Framework/Client Failure Boundary Review

I4-08 classifies FW-041 F-01–06 and reviews integration-required findings before dependent I4-01/03 public package and host
assembly decisions are finalized, alongside I4-06's ownership assessment.
Inventory and design preparation may proceed under the existing entry gates;
this addition does not activate iteration 4 or move iteration-3 blockers.

The review proposes a separation between framework containment, application
failure state and host product lifecycle choices. It must distinguish ordinary
client errors from contract violations/unsafe partial mutation, and assess the
shared failure carrier without assuming generic transport itself is a leak.
Produce a mapping of current contracts to preserved or proposed behavior,
including failure during admission, partial mutation, publication, backend
handoff and teardown. Specify migration order and the owner of each retained
outcome/effect. No replacement API or weaker failure semantics is approved here.

The validation plan covers the public client boundary and Signal Analyzer on all three Static
configurations: client errors displayed without poisoning healthy framework
state; framework faults contained without client switches over internal error
catalogues; contract violations safely rejected; no partial publication,
duplicate action, lost accepted fact or diagnostic-dependent behavior; bounded
Static storage and preserved resource budgets. Identify required compile-time
boundary checks, fault injection, target builds and later measured evidence.
This iteration item commits to an integration-bounded review/proposal and testable migration plan;
implementation requires its separate lifecycle gates.

## Exclusions

- I4-09 buffer assessment and I4-10 authoring API work, transferred to iteration 5.
- Broad compiler upgrade surveys (FW-036), Core-wide/frontend/simulator ownership
  research (FW-037), unrelated cleanup (FW-038), unrelated failure redesign
  (FW-041).
- A new rendering algorithm solely to justify a new backend module, universal
  backend base, new physical backend, independent repository/release system,
  arbitrary Swift lowering or generated expanded view-graph fallback.
- Unreviewed public API exposure, changed ownership/transfer semantics or
  increased budgets hidden inside mechanical package moves.
- Core-wide implementation, a universal owner protocol or simulator delivery
  solely from I4-06 assessment; any adoption needs its own approved contracts.
- Automatic deployment, remote service changes or connected-board flashing.
- Treating old MVP exceptions as approval of extraction regressions.

## Success Criteria and Validation

I4-07, I4-AC-008 and I4-AC-013 are withdrawn. Their IDs remain reserved.
I4-AC-014 covers removal. I4-AC-007 covers the new guarantees.

For I4-AC-003, inspect the supported setup directly. Step and file counts
are optional context. No earlier setup needs to be reproduced or compared.
I4-AC-004/012 retain their behavioral, resource and performance evidence.

| ID | Observable result | Required configurations | Evidence / governing contract |
| --- | --- | --- | --- |
| I4-AC-001 (from IT-AC-001) | Portable presentation imports only GiftUI in a clean external package. Signal Analyzer uses the supported Host. Unused platforms are omitted. | All three Static configurations | Clean-package builds without privileged access, Analyzer dependencies or handwritten framework source lists. Separately inspect Analyzer entry points and dependencies. ADR-008 and applicable SPEC-002/013/014/015. |
| I4-AC-002 (from IT-AC-002) | External recording adapter reuses existing raster/session/validation owners with no copied state machine or second bootstrap | Native Static execution; actual ARMv6/Embedded supported and recording compile/link | Exact fill/glyph/stroke, clipping/order, borrow/transfer, refusal/health/retirement fixtures; SPEC-009/012/014 |
| I4-AC-003 (from IT-AC-003, amended under EI-003) | An application author can start the Host from public dependencies, a preset, root view, application state and documented inputs. An integrator can substitute the recording display through its public binding. GiftUI owns framework wiring, validation and runtime lifecycle on both paths. No copied bootstrap, duplicated framework state machines or handwritten framework storage offsets. | All three Static configurations | Reproduce documented setup and identify prerequisites, generation steps and client responsibilities. Verify substitution under I4-AC-002. Classify SignalAnalyzerTargetHost and firmware assembly duties by owner or retirement. Verify removal of bespoke wiring in sources and builds, failed activation and teardown. SPEC-003/004/005/013/015. |
| I4-AC-004 (renewed IT-AC-004/006) | Signal Analyzer uses the reusable Host and runtime-derived graphs. Preserve applicable framework results and establish transferred Analyzer derivation, semantics, state/actions/pixels/failures and resource/performance results; analyzer regression-only coverage or runtime traversal migration alone is insufficient | All three Static configurations, actual supported targets for timing claims | Final exact artifact/flag comparisons, approved budgets and governing Spec conformance; repeat changed-path connected tests when required |
| I4-AC-005 (from IT-AC-005) | Application and adapter authors can reproduce and customize supported integration; every criterion has an evidenced disposition | All supported build routes | Quick start using the supported host, custom-adapter guide through the same host path, explicit client/host responsibility and resource/capability/diagnostic inventory, Signal Analyzer migration/removal map, package/API compatibility notes; exact evidence identities and human closure |
| I4-AC-006 | Approved compiler/SDK baseline supports the selected external consumer build routes, or each concrete blocker has an evidenced minimum-remedy recommendation and adoption gate | macOS Static, actual ARMv6 Static and Embedded Static integration tooling | FW-036; exact pinned identities, applicable existing P07/lifetime controls and build evidence; retain baseline is valid; no broad version survey or unapproved upgrade |
| I4-AC-007 | The new design assigns ownership, access, last use, failure cleanup and Static guarantees to concrete participants. | Public integration, recording adapter and Analyzer across all three Static integrations | Review decisions and owner contracts before implementation. Verify actual startup, operation, refusal and teardown before adoption, including allocation, stack, capacity and any asynchronous completion. |
| I4-AC-009 | F-01–06 are classified by integration dependency; required public host failure/lifecycle decisions have review, affected ADR/Spec mapping and ordered migration/validation plan; unrelated findings retain FW-041 follow-up | External package, recording adapter and Analyzer; all three Static configurations addressed | FW-041 / RFC-013; admission, partial mutation, publication, backend handoff and teardown scenarios; no weaker failure/resource semantics or implementation pass inferred from review |
| I4-AC-010 | Reserved ID; delivery transferred to I5-AC-001, not met or waived | Unchanged in iteration 5 | [ITERATION-005](iteration-005-authoring-and-storage-assessment.md); revision-12 transfer |
| I4-AC-011 | Reserved ID; delivery transferred to I5-AC-002, not met or waived | Unchanged in iteration 5 | [ITERATION-005](iteration-005-authoring-and-storage-assessment.md); revision-12 transfer |
| I4-AC-012 (transferred IT-AC-007–010) | Final reusable-host analyzer has complete cost accounting, safe bounded actual compositions and meets the unchanged sustained acquisition/presentation requirements; resolve transferred storage/transfer unknowns before adoption | All three Static configurations; connected Pi and nRF supported artifacts for target claims | P11 exact linked artifacts, complete live-storage/main/IRQ stack, ABI/zero-heap/RAM/flash proof and phase measurements; at least 30 continuous seconds at 80 events/s and four-FPS target cadence, no loss/reordering/duplicates/stale facts/capacity rejection, original SPEC-001 latency/coalescing/frame/state checks; [full transfer map](iteration-003-review/analyzer-delivery-transfer.md#acceptance-transfer-map) |
| I4-AC-014 | I4-11 is complete before Host implementation. No active build, test, contract or plan depends on the removed infrastructure. | Repository and all retained preparation routes on macOS, ARMv6 and Embedded | Check source and package dependencies, generated inputs, scripts, CI, test discovery, documentation links and governance. Build retained routes and run applicable hardware-free checks. Resolve removal regressions and report unrelated failures separately. |

The matrix is macOS Static, Raspberry Pi 1
`armv6-unknown-linux-gnueabihf` Static with framebuffer/PiScreen, and
`nrf52840dk/nrf52840` Embedded Static with the existing TFT composition.
Native rehearsals and target links do not establish connected performance.
Use repository toolchains and target skills, preserve zero-heap Static and VFP
ABI checks, and obtain explicit authorization for required connected operations.

## Dependencies and Open Questions

- PROPOSAL-007 remains accepted and RFC-013 draft. Identify and approve
  replacement guarantees in this iteration. No experiment or repair allowance
  is reset. Do not adopt SPIKE-067 code by moving files.
- Keep existing resource targets for Analyzer. A removed implementation or
  evidence package supplies no assurance for its successor.
- Decide whether the measured owner boundaries require any new core module;
  no module name or inheritance hierarchy is selected by this scope.
- Identify minimal public transitive access and maintainable supported build
  routes after efficiency decisions stabilize the lifetime/storage requirements.

## Revision and Approval History

| Revision | Date | Change / reason | Maintainer approval |
| --- | --- | --- | --- |
| 16 | 2026-12-27 | Replace the I4-AC-003 setup comparison with direct checks of application and integrator responsibilities. Update Pi migration evidence. The prototype at the prior scope revision (`163c8e0e`) was unsuitable as a production reference. | Eugene [approved option C](iteration-003-review/proposal-007-acceptance.md#ei-003-amendment--2026-12-27) for EI-003 and I4-AC-003. |
| 15 | 2026-12-27 | Use one Static configuration per target. Port Pi 1 under I4-02/03. Withdraw the revision 13 repair and its four checks without credit. Preserve resource, behavior, cleanup and connected gates. Prior scope at `7fdf9549`. | Eugene explicitly approved the three Static targets for PROPOSAL-007, I4 and I5, including the Pi port and withdrawal of the former compatibility repair. |
| 14 | 2026-12-27 | Close P08, withdraw I4-07 and I4-AC-008/013, remove Counter prerequisites from I4-01–06/08 and I4-AC-001–007/009. Schedule removal under I4-11 / I4-AC-014 and new guarantees under I4-06 / I4-AC-007. | Eugene explicitly requested deletion of Counter, its scenarios, scoped storage, supporting artifacts and S1–S3 before Host implementation, with guarantees redesigned in I4. |
| 13 | 2026-11-10 | Approve exact SPEC-006 one-engine/typed-adapter clarification and transfer only the named profile binding compatibility route recorded at `7fdf9549` and four named lifecycle/differential tests to I4-07; other shared obligations remain in I3 | Eugene: “Approve both bounded changes. Have the weaker coordinator apply them, update the governing docs, commit, and continue the remaining P10 work autonomously. Involve yourself only for genuine decisions.” |
| 12 | 2026-11-08 | Narrow I4-05/06/07/08 to integration dependencies; transfer I4-09/10 and I4-AC-010/011 to iteration 5; revise waves/priorities, preserve revision-11 safety gates | Eugene: “Please narrow iteration 4 as recommended, move I4-09 and I4-10 to the next iteration, and update the waves, priorities, and dependent documents.” |
| 11 | 2026-11-08 | Permit closeout with S1–S3 unmet and affected reuse blocked; retain remaining gates | [Explicit restricted-use disposition](iteration-003-review/p08-unmet-safety-closeout-disposition.md) |
| 10 | 2026-11-08 | Freeze P08 UNMET; transfer counter composition certification and dependent adoption; preserve shared safety blockers and revise entry gates | [Explicit approval and allocation](iteration-003-review/p08-freeze-and-certification-transfer.md) |
| 9 | 2026-11-08 | Transfer analyzer P09–P12 to iteration 4; retain P08/framework/counter validation and revise entry gates without waiving acceptance | [Explicit approval and transfer map](iteration-003-review/analyzer-delivery-transfer.md) |
| 1 | 2026-10-09 | Transfer backend/package/external-host delivery after iteration-3 memory and efficiency work | [Explicit sequencing approval](iteration-003-review/efficiency-sequencing-approval.md) |
| 2 | 2026-10-11 | Add I4-05 / I4-AC-006 compiler assessment; upgrade adoption remains separately gated | Eugene: “Please add this as a task to the next iteration.” In context, “this” is evaluation of the cost and impact of bumping Swift; [request record](../future-work/fw-036-swift-compiler-upgrade-assessment.md#disposition) |
| 3 | 2026-10-13 | Add I4-06 / I4-AC-007 Core-wide storage ownership assessment, including frontend/backend/platform and PC simulator boundaries | Eugene: “Add the produced future work item to the next iteration scope.” The item is FW-037; [request record](../future-work/fw-037-core-wide-storage-ownership-generalization.md#disposition) |
| 4 | 2026-10-13 | Add I4-07 / I4-AC-008 full RFC-015 delivery; retain only necessary changes and their complete proof in P08 | Eugene: “Please include full RFC 015 scope work into the next iteration, while preserving P08 staying focused on the only necessary changes”; [allocation and provenance](iteration-003-review/rfc-015-delivery-allocation.md) |
| 5 | 2026-11-07 | Add I4-08 / I4-AC-009 framework/client failure-boundary review, proposal and migration/validation plan; architecture and implementation remain gated | Eugene: “Put it into the next iteration scope and commit”; [full request and scope](../future-work/fw-041-framework-client-failure-boundary.md#disposition) |
| 6 | 2026-11-07 | Add I4-09 / I4-AC-010 fixed-buffer InlineArray/Span assessment; implementation and compiler adoption remain separately gated | Eugene: “please formalize it in the future work item and add to the next iteration”, followed by “and commit”; [request record](../future-work/fw-042-inline-array-and-span-storage-assessment.md#disposition) |
| 7 | 2026-11-07 | Add I4-10 / I4-AC-011 RFC-016 review and gated authoring API migration; preserve accepted profile architecture and existing entry/implementation gates | Eugene: “please add work on this rfc and changes into the next iteration and commit”; “this rfc” refers to the drafted RFC-016 and its migration plan |
| 8 | 2026-11-07 | Strengthen I4-03 / I4-AC-001–005 with encapsulated reusable hosts and mandatory Signal Analyzer adoption; retain draft RFC-013 and all architecture/implementation gates | Eugene: “Please capture this explicitly in RFC-013 and strengthen the iteration-004 acceptance criteria, including migrating Signal Analyzer to the reusable host. Update dependent documents and commit.” |

## Closure and Follow-up

Obtain human closure with evidence for I4-AC-001–007/009/012/014 and
transferred Analyzer work. Record unmet results and explicit exceptions.
Keep withdrawn and transferred IDs distinct from passed checks.

## Deferred and Follow-up Work

[Iteration 5](iteration-005-authoring-and-storage-assessment.md) receives FW-042's
assessment and RFC-016 authoring delivery, with reciprocal item/criterion mapping.
FW-042 remains captured; RFC-016 remains draft.

Broader compiler, ownership, cleanup and failure questions remain in
[FW-036](../future-work/fw-036-swift-compiler-upgrade-assessment.md),
[FW-037](../future-work/fw-037-core-wide-storage-ownership-generalization.md),
[FW-038](../future-work/fw-038-scoped-contract-validation-cost.md) and
[FW-041](../future-work/fw-041-framework-client-failure-boundary.md). Revisit when
a named consumer dependency or measured integration limitation demonstrates need;
they are not automatically assigned to iteration 5.

## References

- [RFC-016: Observable Model Authoring API](../rfcs/rfc-016-observable-model-authoring-api.md)

- [ITERATION-003 and approved baseline](iteration-003-dev-ux-improvement.md)
- [Approved sequencing and activity plan](iteration-003-review/memory-efficiency-plan.md)
- [PROPOSAL-007](../proposals/proposal-007-external-application-integration.md)
- [RFC-013](../rfcs/rfc-013-external-application-and-backend-integration.md)
- [EXP-002](../explorations/exp-002-backend-and-application-integration-shapes.md)
- [FW-016](../future-work/fw-016-post-mvp-package-distribution-topology.md),
  [FW-030](../future-work/fw-030-application-integration-experience.md)

## Failure Boundary Follow-up

- [FW-041](../future-work/fw-041-framework-client-failure-boundary.md) records the
  mixed failure ownership findings and candidate separation. I4-08 schedules its
  review; capture and scope approval do not select its architecture.
