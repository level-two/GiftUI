# Working plan for RFC-013 · Composable Host Infrastructure

**Deliverable.** Revise the existing English RFC-013 into a coherent design that a maintainer can review. Update a related draft RFC only where a specific decision belongs to it. Deliver an evidence-backed list of unresolved questions and an independently reviewed diff. The decision to approve belongs to the maintainer.

**Repository record.** Moved from the supplied local attachment on 28 November
2026. This is a preparation workflow, not architecture authority. The
[review handoff](README.md) records execution, evidence, later maintainer steering
and remaining decisions. The [28 November Proposal acceptance](../../iterations/iteration-003-review/proposal-007-acceptance.md#revision-acceptance--2026-11-28)
resolved the historical scope warning below; it did not approve RFC-013.

## Inputs and authority

- Use the [iteration-004-host branch](https://github.com/level-two/GiftUI/tree/iteration-004-host). Record the starting commit and any pre-existing local edits. Read the applicable [AGENTS.md](../../../AGENTS.md), [Feature Lifecycle](../../engineering/FEATURE_LIFECYCLE.md), [Documentation Rules](../../engineering/DOCUMENTATION_RULES.md), [RFC template](../../templates/rfc.md) and [feature manifest](../../features.yaml).
- Read [Vision](../../VISION.md), [Principles](../../PRINCIPLES.md), [PROPOSAL-007](../../proposals/proposal-007-external-application-integration.md) and [RFC-013](../../rfcs/rfc-013-external-application-and-backend-integration.md). Follow links to owner ADRs, Specs, related RFCs and relevant source or fixtures. Compare supplied Proposal revisions with the repository revision and its [acceptance evidence](../../iterations/iteration-003-review/proposal-007-acceptance.md). Record which revision and approval evidence govern each outcome; the later explicitly accepted repository revision governs this preparation.
- Read the supplied [Composable Host working paper](../../discovery/giftui-host-architecture-working-paper.md). Its primary source baseline predates this branch. Use its findings, role scenarios and probes to identify questions and alternatives. Recheck claims against the pinned checkout. If private links are inaccessible, use supplied copies or request the missing named input while continuing independent work.
- Historical input state when this plan was supplied: the consolidated Proposal was draft. EI-001–005 and the original constraints had been accepted. EI-006–008 and the change to the resource-ceiling policy were proposed. Check for subsequent explicit acceptance. Until verified, preserve the accepted ceilings obligation **before implementation**, label proposed outcomes wherever used, and flag any recommendation contingent on scope approval. An unavailable measurement stays unknown.

## Requirement wording and validation scope

Validate application independence by replacing a client application with another
using currently supported features and fitting configured resource limits. Pin
Core, Host internals and reusable adapters; change only application-owned
presentation, state, behavior and documented assembly inputs. Both applications
must build and run through public contracts without privileged access, copied
framework code or a dependency on the original application's bootstrap.

Define this check by the substitution and its observable invariants, not a named
example application. Record actual application identities in execution evidence
for reproducibility. Preserve historical named source findings without making
those names requirements of the test. Use fresh sessions, not runtime hot-swap;
compare each application with its own expected behavior. The check targets
coupling, API completeness and reuse, not new feature support. EI-003 still needs
an equivalent candidate/control workload separately from application substitution.

The [RFC Requirements](../../rfcs/rfc-013-external-application-and-backend-integration.md#requirements)
retain EI traceability; this wording does not approve the RFC or change existing
ADR/Spec contracts.

## Iterations

At the end of each pass, integrate the supported changes into the actual RFC, update Open Questions, and record what changed, what evidence was found and what the next pass needs. A short checkpoint in the task or PR is sufficient. Reopen an earlier pass when new evidence invalidates its premise.

| Pass | Work and research | RFC change and exit check |
| --- | --- | --- |
| 0 · Establish the baseline | Compare branch, supplied revisions, accepted decisions, implementation evidence and discovery. Make a working map of finding → EI/role → owning document → existing coverage → gap. Inspect RFC-013’s existing alternatives, questions and decision summary before assigning research. | Revise Context, Scope, Requirements and Constraints. Separate accepted obligations from proposals. Identify the smallest set of decisions that must hold together. Each material gap has an owner or an explicit ownership question. |
| 1 · Compose the stack | Trace application substitution within supported features and resource limits, from entry point to runtime, rendering, endpoint and presentation. Compare generic integration, maintained preset and product-owned assembly. Trace substitution of one display adapter and one transport, including the language bridge. Inspect SPIKE-014 and current public access. | Update Proposed Design, Module Responsibilities, Public API Impact and Alternatives. Show who supplies, configures, starts and may replace each participant. Separate common obligations from reference raster details. Mark illustrative APIs as candidates. |
| 2 · Drive and stop a session | Trace start, update, wakeup, callback context and reentry, partial activation failure, stop and any proposed restart. Exercise an external scheduler, borrowed storage and a second client on a shared peripheral. Inspect the current synchronous operation-stream contract and the precise P08 dependency before proposing delayed retirement. | Update lifecycle, Backend Impact, Compatibility and Risks. A reader can name the owner, valid lifetime, failure recipient and release condition at each transition. Distinguish a borrowed operation stream from driver-owned or explicitly retained transfer data. Identify unresolved stop progress for a stalled driver. |
| 3 · Validate the assembled configuration | Trace a screen requirement through component declarations, resolution, probing and publication. Use a scroll-capable controller behind a region-write-only adapter. Change one component and determine which capabilities, reservations and support evidence must be reconsidered. Trace provision, capacity, aliasing, lifetime and opaque driver costs. | Update Capabilities Impact, Static / Embedded Impact, Performance and Memory / Binary Size. Distinguish configuration facts, probe-dependent facts, run-time failures, estimates and measured values. Identify which facts must exist on-device and what can be emitted at build time. |
| 4 · Try to disprove the design | Walk the same decisions through macOS Native Application Host (Dynamic and Static), Linux Display Host (Raspberry Pi 1 ARMv6 Dynamic), and Zephyr Generic Embedded Host (nRF52840-DK Static). Check EI-003’s matched setup comparison and the original and replacement applications against the public integration contracts. Review all ten role scenarios. Use dual-stack coexistence and the future Hardware Validation Lab to challenge hidden ownership, presentation and timing assumptions. | Complete Testing Strategy, Alternatives, Compatibility and Deferred Work. For each significant claim identify the configuration, smallest discriminating check, evidence obtained, and remaining limitation. Distinguish fixture, cross-build and device evidence. Off-board replay addresses logical observations; physical timing and DMA need appropriate target evidence. |
| 5 · Reconcile owners and prepare decisions | Follow RFC-013’s links to RFC-002/008/009/011/014 and additional owners found during audit. For each, quote or locate the specific guarantee RFC-013 consumes or would change. Check whether the owner is draft, approved or historical. | Add a reference for consumed guarantees. For a changed draft guarantee, prepare the smallest coherent companion edit. For an accepted decision, identify the amendment route and dependency. Update links and manifest where required. Draft Decision Summary entries with alternatives, consequences and affected owners. |
| 6 · Independent review and revision | Give an independent reviewer the integrated diff, baseline, source references, open questions and the [independent reviewer brief below](#independent-reviewer-brief). Resolve findings, repeat affected checks and request a focused rereview of material changes. | Deliver the reviewed draft, companion changes, review disposition and remaining maintainer decisions. Keep approval blockers visible. An unresolved blocker is a valid handoff outcome. |

## Role-based thought experiments

Run a short adversarial walkthrough during passes 1–3, before the design settles. Repeat it after a substantive change to ownership or guarantees. Pick roles whose incentives or authority differ at this particular boundary. In pass 4, check coverage of all ten Proposal roles and record where a role adds a distinct challenge. Select cases by architectural leverage; the full cross-product of roles and targets is unnecessary.

| Boundary under challenge | Starting situation and role conflict | Question that could invalidate the design |
| --- | --- | --- |
| Preset override and support | An indie developer replaces the display in a working preset. The board vendor owns the wiring defaults; the component vendor has verified the controller over another transport. | Which party can claim the new assembly works? Can the developer discover exactly which evidence still applies before using it? |
| Session shutdown | A product integrator wants to stop GiftUI while a second UI client still needs the SPI bus. A porter knows the first driver cannot cancel its transfer. | Can both parties follow the proposed contract and still free a live buffer, reset the bus, or wait forever? Who can actually observe completion? |
| First screen and external extension | A hobbyist follows the generic example, then adds an existing driver. The GiftUI maintainer must preserve board independence and a bounded support commitment. | At which first step does either party need a private initializer, privileged package access, or a new Core dependency? |
| Deterministic testing and opaque costs | QA reproduces an interaction off-board. A commercial developer must decide whether to ship the same profile with an opaque display driver. | Could the same passing replay be mistaken for proof of device timing or memory fit? What evidence can the product owner actually obtain? |

For each selected case record a compact **thought experiment** alongside the affected decision or in the review notes: candidate guarantee, role and goal, configuration and initial state, disturbance, predicted observation, and the pass/fail criterion. Follow the sequence from the viewpoint of each participant. Try a competing design under the same conditions. Record the consequence: retain the design with rationale, revise the boundary, add an open decision, or commission a specific probe. Link the result to the affected RFC passage. A counterexample can expose an internally contradictory guarantee; actual compiler, driver, timing and memory behavior still need empirical evidence. Label predictions explicitly. The reviewer should invent at least one fresh scenario independently.

## Evidence and open questions

Research the question that could change a decision. Start with accepted project documents, then inspect code, package visibility, fixtures and previous experiments at a named revision. When sources disagree, state the documented obligation and observed implementation separately. Use a focused disposable probe if inspection cannot distinguish the alternatives. For external behavior, cite versioned upstream documentation or source and explain its applicability. Use competitor examples when they test a concrete assumption. Record target, command or method, result and limitation for executed checks. Mark unavailable tools, hardware and unrun probes explicitly.

For resource investigations, the [working paper §24.17](../../discovery/giftui-host-architecture-working-paper.md#2417-follow-up-boundary-probe-register) suggests RP-01/03/04/08/09 as starting points. Select the smallest probe that resolves the live question. A failed startup after acquisition, for example, can distinguish who unwinds registrations and whether a borrowed peripheral remains usable. Follow existing project restrictions on stopped experiments and previous P08 work.

Maintain one canonical register under [Open Questions in RFC-013](../../rfcs/rfc-013-external-application-and-backend-integration.md#open-questions). Link to it from affected sections. Use stable local question IDs so a reviewer can track closure across edits.

| ID and exact question | Why it matters / affected EI or decision | Options and current evidence | Missing evidence or deciding authority | Next discriminating action | Disposition |
| --- | --- | --- | --- | --- | --- |
| Example · When may a product reclaim a supplied buffer if stop races a driver completion? | Session ownership, EI-004 | Identify which payload is outstanding and the current owner's guarantee | Driver contract and owner review | Trace an uncancellable transfer during stop and locate the release event | Approval blocker if the public stop guarantee depends on it |

Distinguish evidence questions, maintainer choices and external dependencies. Carry unresolved scope and resource-policy changes explicitly. Close a question by linking the evidence or human decision and updating the design text. Move an independent future item into Deferred and Follow-up Work with its owner or record and revisit trigger. Simulator fidelity, IDE integration, generalized allocation/accounting and full dual-stack orchestration are useful design pressures. Revisit their delivery scope only when authorized.

## Independent reviewer brief

Preserved from the user's companion assignment so this plan is self-contained.
After integration, use a fresh reviewer who did not author the reviewed sections.
Select the strongest available appropriate reasoning model at high effort and
record it when exposed. Supply the plan, source baseline, current RFC, related
diff, evidence and open questions. If independent review is unavailable, record
the limitation and label any substitute as a self-check.

> Try to find a counterexample to each proposed decision. Invent at least one
> role-based thought experiment absent from the authors' examples and report
> its consequences. Trace at least one external consumer and one failed or
> interrupted session. Check the authority and scope of EI-001–008, the
> resource-ceiling amendment, ownership and P08 boundaries, all three Hosts /
> four configurations, effective capability resolution, and the distinction
> between demonstrated behavior and proposed validation. Look for conflicting
> owner contracts, duplicated authority, circular draft dependencies, unsupported
> assumptions, impractical Static obligations, and deferred questions that
> actually block approval. Return findings in severity order with location,
> violated premise, evidence, concrete impact and suggested correction or
> decision. Identify checks you could not perform.

Address each finding with an edit, a supported rebuttal, or an explicitly owned
open question. Request focused rereview for consequential changes. Independent
review supplies evidence; only a human can approve the RFC or accept an ADR.

## Final handoff

1. Supply the RFC diff, related document dispositions and the baseline used. Explain each substantive companion edit.
2. Summarize evidence gathered, failed or unexecuted checks, and independent review findings with their dispositions.
3. Present outstanding blockers first. Give each maintainer choice its alternatives, recommendation, consequence and required decision. Separate independently deferrable work.
4. Identify candidate ADRs on composition, session/lifetime, and publication of effective capabilities, reservations and profile evidence. Merge or split candidates when the decisions can change independently. List potentially affected Specs and the contract each would inherit.
5. Verify template completeness, front matter, manifest consistency, local links and project documentation checks. Check the final diff for accidental status or scope changes. RFC approval permits ADR extraction. Human ADR acceptance precedes detailed Spec work.
