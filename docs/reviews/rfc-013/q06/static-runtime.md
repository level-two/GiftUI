# Static runtime transition

27 December 2026 · Post-MVP Host design · Source baseline `7fdf9549d2a1a94cdc68b5807c761e6dc05ebc90`

## Maintainer direction

The maintainer [approved](../../../iterations/iteration-003-review/proposal-007-acceptance.md#revision-acceptance--2026-12-27)
one Static configuration per target for PROPOSAL-007, I4 revision 15 and
I5 revision 3. The design retains mandatory reservations. [RFC-013](../../../rfcs/rfc-013-external-application-and-backend-integration.md#static-runtime-scope)
now targets one Static execution path across three integrations. The
[earlier comparison](../../../explorations/exp-003-runtime-profiles-and-allocation.md)
supplies qualitative evidence only. Maintaining fewer variants may reduce
work after migration. Porting the Pi path requires new work up front.

The application chooses a Host and workload. The preset arranges fixed
storage or uses concrete loans. No runtime-profile selector, allocator
parameter, second bootstrap or automatic heap fallback is
needed. A configuration can still identify Static for reproducibility.
Changing state, runtime-derived view graphs and adaptive use of a bounded
workspace remain possible. Swift standard-library linkage is independent.

The [Q06.2 decision](../../../rfcs/rfc-013-external-application-and-backend-integration.md#static-allocation-boundary)
scopes zero heap to GiftUI. External allocation policy stays with the
provider. The target checks below remain necessary for adoption.

## Target and evidence

| Integration | Source observation | Required check before adoption |
| --- | --- | --- |
| macOS Native Application Static | [Static entry](../../../../Sources/SignalAnalyzerMacOSStatic/main.swift) exercises a harness. | Verify actual native lifecycle, input, wake, first ordinary frame, failed startup, stop and the allocation boundary with platform services. |
| Raspberry Pi 1 Linux Static | [Pi entry](../../../../Sources/SignalAnalyzerRaspberryPiARMv6/main.swift) still calls the previous assembly. The [build script](../../../../scripts/raspberry-pi/build.sh) sets a profile-specific define independently of Swift linkage. The [pipeline](../../../../Sources/SignalAnalyzerTargetHost/) reserves an array. | Establish fixed storage for the actual Pi workload, including input, rendering and transfer. Inspect transitive dependencies, generated inputs, linked allocation paths and stack on `armv6-unknown-linux-gnueabihf`. Exercise framebuffer/PiScreen and connected behavior separately. |
| nRF52840-DK Zephyr Embedded Static | [Firmware regions](../../../../firmware/nrf52840/applications/signal-analyzer-static/include/static_host_storage.h) are a storage example. | Requalify the selected `nrf52840dk/nrf52840` image, TFT path, VFP calling convention, memory and last access. No Pi capacity follows from these regions. |

For all three, compare the same Analyzer behavior, ordered output, state,
actions, admission, publication, refusal and cleanup, plus the recording
adapter. Preserve the workload, timing and accounting obligations. Record
independent target evidence. A renamed preset, a linked binary or a native
rehearsal cannot establish zero heap or physical completion. An earlier Pi
trace can serve as historical behavior evidence. Under I4 revision 16,
[EI-003](../../../rfcs/rfc-013-external-application-and-backend-integration.md#client-setup-and-adapter-replacement)
checks the supported workflow directly on each target, including the Pi port.

## Contract and source gaps

Accepted ADRs and approved Specs remain in force pending owner review.
The scope decision alone authorizes no deletion or new code.
Keep the closed MVP and earlier reports as historical evidence.

| Owner | Difference and next gate |
| --- | --- |
| Architecture and package owners | ADR-006 requires two realizations and differential tests. Review a successor under [RFC-002](../../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#static-integration), plus the effects on ADR-007/008/026/038 and observation, drawing and execution owners. Preserve one portable meaning. Obtain decisions before changing the approved contracts. |
| Runtime and Host | SPEC-013/015 describe two profiles and four presets. [Preset identities](../../../../Sources/GiftUIHostConfiguration/HostConfigurationValues.swift) lack Pi Static. Review construction, audits, finite limits, errors and teardown including the Q06.2–4 boundaries. Revise acceptance criteria and plans before relying on the smaller matrix. |
| Application, packaging and Backend | Review SPEC-001/002/014 and EI-001–004. [Package.swift](../../../../Package.swift) still wires both runtimes. Qualify the Static consumer graph, including Pi adapters, before retiring obsolete dependencies. Inventory separate opt-in conveniences by actual use. |
| Cross-feature tests | Review SPEC-003–012 for explicit profile rows in failure, capability, text, traversal, layout, rendering, execution, observation, interaction and drawing fixtures. Preserve behavioral checks across targets. Replace mandatory profile comparisons only under reviewed owner amendments. |
| Validation and release | [Test runner](../../../../scripts/test.sh) still defaults to the earlier macOS route and runs the withdrawn binding check. Reconcile scripts, CI, fixtures, guides, P09–P12 plans and evidence with approved successors. Preserve independent Static lifecycle and cleanup tests. Record a withdrawn comparison as withdrawn, never passed. |

Keep existing commands until the corresponding implementation migrates.
A production cutover needs approved owner contracts, updated plans and
fresh build and conformance evidence. Revisit this record with each
owner change. [FW-063](../../../future-work/fw-063-additional-runtime-profile.md)
covers a future profile only. Static feasibility and Pi migration stay
with the current design.
