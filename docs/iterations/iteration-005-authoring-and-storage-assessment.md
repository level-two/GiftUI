---
id: ITERATION-005
title: Authoring and Storage Assessment
status: approved
revision: 3
approved_revision: 3
created: 2026-11-08
updated: 2026-12-27
features:
  - observable-reference-state
  - external-application-integration
approval: "Revision 3, 2026-12-27. Eugene approved the Static target matrix for PROPOSAL-007, I4 and I5. See Revision and Approval History."
related_future_work:
  - FW-042
closure: null
---

# ITERATION-005: Authoring and Storage Assessment

## Goal

Improve model authoring for applications on the supported reusable hosts, and
establish evidence-based recommendations for fixed-buffer storage. This post-MVP
iteration receives two existing commitments from iteration 4; it does not promise
buffer replacement or approve RFC-016's proposed API.

## Included Scope

| Item | Source / feature | Intended outcome | Lifecycle routing |
| --- | --- | --- | --- |
| I5-01 — Fixed-buffer InlineArray/Span assessment | I4-09 / I4-AC-010; FW-042; external-application-integration | Inventory tuple buffers; recommend migrate/retain/defer from layout, allocation, copying, borrowing, lifetime and stable-address evidence | Assessment only; bounded Exploration/Spike as needed, normal maintenance or contract gates before adoption |
| I5-02 — Observable model authoring API | I4-10 / I4-AC-011; RFC-016 / accepted PROPOSAL-005; observable-reference-state | Resolve Q1–Q5 and deliver approved generated authoring support; verify focused cases, migrate Signal Analyzer and document the supported surface | Human RFC approval, required ADR acceptance and Spec approvals, ready plan before production implementation; RFC-016 remains draft |

## Waves and Priorities

P0 means a named dependency or acceptance gate; P1 is required delivery;
P2 is the bounded assessment, still required for closure.

| Wave | Work / priority | Exit |
| --- | --- | --- |
| W0 — Baseline and decisions | I5-02 API/build contract preparation P1, approvals P0 before implementation; I5-01 assessment P2 | Pin iteration-4 host/compiler/SDK/evidence baseline; review Q1–Q5, obtain required contracts/ready plan; inventory storage candidates and evidence gaps. No compiler upgrade implied. |
| W1 — Authoring implementation and tests | I5-02 P1, applicable ownership and resource checks P0 | Exercise generated code, rejection diagnostics and mutation behavior with small tests across the three Static configurations. |
| W2 — Analyzer and final validation | I5-02 P1; final conformance P0; I5-01 final recommendations P2 | Migrate Analyzer on the qualified I4 Host and verify end-to-end behavior. Complete both criteria, resource comparisons and migration guides. Any buffer adoption remains separately gated. |

Storage assessment can proceed alongside authoring work; it is not a prerequisite
unless a concrete approved contract depends on it. Design preparation may begin
earlier, but production migration uses the qualified iteration-4 host baseline
and normal implementation gates. No duplicate host bootstrap is required.

## Exclusions

- Reopening iteration-4 host extraction, package topology or analyzer certification.
- Automatic buffer replacement, compiler upgrade or Core-wide ownership redesign.
- Resource-budget changes, weakened observation/ownership semantics or automatic
  connected-board flashing/deployment.

## Success Criteria and Validation

Both items use the qualified Static matrix from I4. The assessment outcome and focused authoring tests remain unchanged.
Old I4 IDs remain reserved as transfer references, not passes.

| ID | Observable result | Required configurations | Evidence / governing contract |
| --- | --- | --- | --- |
| I5-AC-001 | Fixed-buffer assessment inventories tuple candidates and records migrate/retain/defer recommendations with ownership, borrowing and lifetime rationale; distinguishes semantic tuples, ABI storage and pinned/asynchronous buffers | macOS Static, Raspberry Pi 1 ARMv6 Static and nRF52840 Embedded Static feasibility on identified toolchains | [FW-042](../future-work/fw-042-inline-array-and-span-storage-assessment.md): layout/stride/alignment, backing and temporary/copy costs, zero-heap/stack/RAM/flash implications, lifetime/exclusivity negative controls and positive twins, stable-address constraints; reproducible evidence or explicit gaps, affected contracts and adoption gates; no replacement or compiler upgrade implied |
| I5-AC-002 | RFC-016 Q1–Q5 have reviewed resolutions; required decisions and Spec amendments are explicitly approved; small tests verify generated code and diagnostics. Signal Analyzer uses the supported authoring surface without handwritten observation SPI, with complete migration/conformance dispositions | macOS Static, Raspberry Pi 1 ARMv6 Static and nRF52840 Embedded Static | OA-01–07 and M0–M6 evidence: generated-source/diagnostic fixtures, service/fact and actual dispatcher integration, ownership/refusal/reporting equivalence, resource comparisons and migration guide; unresolved approval or unimplemented migration remains unmet unless explicitly excepted |

The three configurations are macOS Static, Raspberry Pi 1 ARMv6 Static,
and nRF52840 Embedded Static. Preserve zero-heap/ABI/resource controls and exact
source/compiler/artifact identities. Connected operations need explicit user
authorization; a native rehearsal or target build is not hardware certification.

## Dependencies and Open Questions

- [ITERATION-004 revision 15](iteration-004-backend-and-application-integration.md)
  supplies the qualified Analyzer Host and its approved integration contracts.
  No second application is required. Iteration 4 has no RFC-016 dependency.
- RFC-016 Q1–Q5 and downstream approvals remain open; scheduling does not resolve
  them. Follow M0–M6 and OA-01–07, preserving portable behavior across all three targets.
- FW-042 uses actual compiler/ownership evidence from the adopted baseline; retain
  or defer is a valid candidate disposition with recorded reasons and gaps.

## Revision and Approval History

| Revision | Date | Change / reason | Maintainer approval |
| --- | --- | --- | --- |
| 3 | 2026-12-27 | Apply the I4 Static matrix to W1/W2 and I5-AC-001/002. Retain the assessment and authoring scope. Prior scope at `7fdf9549`. | Eugene explicitly approved the three Static targets for PROPOSAL-007, I4 and I5, including the Pi port and withdrawal of the former compatibility repair. |
| 2 | 2026-12-27 | Remove the Counter prerequisite from I5-02, W1/W2 and I5-AC-002. Keep the four configurations and I5-01 intact. | Eugene explicitly selected Signal Analyzer and small authoring tests for I5. |
| 1 | 2026-11-08 | Receive I4-09/I4-10 as I5-01/I5-02 and I4-AC-010/011 as I5-AC-001/002, without widening their commitments | Eugene: “Please narrow iteration 4 as recommended, move I4-09 and I4-10 to the next iteration, and update the waves, priorities, and dependent documents.” |

## Closure and Follow-up

Disposition I5-AC-001/002 with exact evidence, unmet results or explicitly approved
exceptions before human closure. Capture recommendations not adopted through
FW-042 or linked follow-up artifacts; assessment completion does not approve
replacement. Iteration closure does not advance feature/Specification statuses.

## References

- [RFC-016](../rfcs/rfc-016-observable-model-authoring-api.md)
- [FW-042](../future-work/fw-042-inline-array-and-span-storage-assessment.md)
- [Iteration 4](iteration-004-backend-and-application-integration.md)
