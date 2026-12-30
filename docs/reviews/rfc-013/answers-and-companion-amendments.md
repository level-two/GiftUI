# RFC-013 maintainer answers and companion amendments

## Provenance and authority

Baseline: `87490c93f792170891a21fad8446c8e93639bb33`, branch
`iteration-004-host`, 28 November 2026. Pre-existing uncommitted edit:
Markdown table formatting in `docs/reviews/rfc-013/README.md`; preserved.
[Attached answers](maintainer-answers-2026-11-28.md) are retained verbatim as
review input. The user requested their integration and authorized “updating
other related RFCs - putting them into draft state”; subsequently: “you can
keep related ADRs as is - later we will revise them during RFC acceptance”.

These instructions authorize the draft revisions and resolve design direction,
not approval of RFC-013, acceptance of new ADRs, detailed Spec changes or
implementation. Existing ADRs and Specs are unchanged and remain authority.
The prior approved owner RFC text is retained below each new amendment; its
exact baseline remains available in Git. Current draft metadata identifies the
reopened document, not a revocation of decisions already accepted in ADRs.
Historical review statements in the earlier README describe their dated pass;
this record and the current RFC question register supersede its earlier claim
that no companion RFC was being changed.

## Answers integrated

- Q01: one serialized non-reentrant wake; bounded outcomes preserve mutation,
  publication, handoff and allowed next actions. F-01–06 is now a case-by-case
  table, including initial root failure and partial mutation. The table remains
  open for failure-owner review as requested.
- Q02: retain synchronous idempotent teardown for Host-owned **and borrowed**
  state. Admit independently completing platform work only with wholly valid
  independent backing/context and no path into retired Host state. Same rule
  after partial startup; two-phase shutdown only as separate future amendment
  if a required integration cannot qualify.
- Q03: focused typed public assembly shared by presets and external clients,
  including input/wake and exact resource binding. Separately built consumer
  must exercise preset then substitution. Names/signatures remain Spec work;
  construction edges remain subject to ADR-038 review.
- Q04: immutable stack snapshot, independent screen requirement/fallback
  evaluation owned by GiftUICapabilities before each workload begins. A requires
  scroll and rejects; B permits redraw and runs on that same Host; C is independent.
  Platform facts are acquired outside pure validation. No Host-wide scroll mode.
- Q05: architecture establishes claim rules; configuration owner maintains
  reproducibility/checks, release owner publishes support. Individual assignments
  and supported variants are evidence-backed release decisions, not blockers to
  accepting the architectural rules. I4 scope expansion still requires approval.

## Companion scope

> **30 December 2026.** The table records the November baseline. The
> [Q04 review](q04/public-contract.md#результаты-для-инструментов) defers
> the public façade and standalone inspection to [FW-069](../../future-work/fw-069-capability-inspection.md).
> Requirements now cover all declared uses before activation.

| RFC | Draft amendment | Existing authority kept |
| --- | --- | --- |
| [RFC-002](../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#rfc-013-companion-amendment--2026-11-28) | Focused public assembly/import boundary and ADR-038 edge review | ADR-007/008/038, SPEC-002 and owner contracts |
| [RFC-003](../../rfcs/rfc-003-deterministic-text-rendering-architecture.md#rfc-013-companion-amendment--2026-11-28) | Public exact resource binding; package/realization identity and last-consumer lifetime | ADR-021–023, SPEC-005/007/008/014/015 |
| [RFC-005](../../rfcs/rfc-005-failure-diagnostics-propagation.md#rfc-013-companion-amendment--2026-11-28) | Bounded public failure projection, F-01–06 case review and exact state distinctions | ADR-014–016 and existing exact owner sums/policy |
| [RFC-006](../../rfcs/rfc-006-capability-system-architecture.md#rfc-013-companion-amendment--2026-11-28) | Minimal scrolling/fallback extension, typed façade, independent screen requirements | ADR-017–020 and existing SPEC-004 resolver |

RFC-008/009/011/014 remain approved: observation, Canvas, action and scoped
ownership guarantees are consumed unchanged. No asynchronous operation-stream
or two-phase Host teardown is selected, so no separate execution amendment is
needed now. Each companion contains scope, alternatives, consequences, proposed
checks and an explicit owner boundary. Reciprocal references are coordination,
not dependence on another draft as authority. Detailed API or implementation
selection cannot rely on the amendments before their gates.

## Evidence and checkpoint

Read-only source/contract audit at the baseline verified SPEC-013 lines 739–818,
965–1004 and 1093–1116, and SPEC-015 lines 1288–1311 and 1497–1547: exact rejection
and execution context, actual mutationApplied, prepublication discard versus
postpublication nonrollback, owner-permitted prior-root containment, post-handoff
health, and no-root activation failure. These support the F-01–06 table. The
independent research worker reported no compiler, hardware or P08 runs and no
proof of normalizer equivalence. Q06/Q07 remain empirical gates.

Checkpoint: answers integrated, owner drafts reopened with preserved baseline,
F-01–06 supplied and Q05 architectural/release decisions separated. Remaining
review: Q01 exact projection/table, Q03 export closure/construction inventory,
Q04 vocabulary/façade/probe ordering. Next: independent review and documentation
checks. No commit or publication requested.


## Independent review and corrections

Fresh read-only reviewer: GPT-6.2 Astra, high reasoning effort, not an author.
The review checked the attachment, RFC-013, all four companion amendments and
applicable SPEC-001/009/013/015 ownership. No build, target or P08 execution.

| Finding | Correction / disposition |
| --- | --- |
| F-02a could clear pre-existing dirty intent when a recovery cycle has no new mutation | Preserve already-dirty state; added partial-mutation → dirty recovery → layout failure trace. mutationApplied is not a universal dirty-state reset |
| Teardown tables under-specified caller-loaned buffers | All direct/transitive Host-owned or borrowed backing/context must retire before return; independent platform backing cannot be a loan reclaimable on return. Partial failing registration included |
| F-04 conflated business UI failure with ordinary admission overflow and terminal exhaustion | Split F-04a/b/c; rejected ordinary fact remains unapplied, separately reserved failure fact may update UI; preserve source detach/stop and fresh-graph terminal rules |
| F-02b unspecified recovery could imply automatic retry | Explicit renderProduction/frameOffer failure clears failed presentation intent, keeps published semantics/prior routing and requests no automatic retry |
| F-06a failed to separate below-limit refusal from third refusal and allowed from selected policy | Below-limit allows pacing or quiescence; current preset selects pacing; third refusal is terminal. Required-facility loss may occur before any offer/candidate |

Predicted counterexamples (not executed): after partial mutation, a layout failure
on recovery with no new facts must not erase prior dirty state; after teardown,
a product recycling a loaned pixel buffer must never race old DMA even when
callbacks were disconnected. The revised owner tables address both at document
level; actual route qualification remains Q06.

## Validation and retained limitation

- `ruby scripts/governance/build-authority-graph.rb --check`: PASS (221 nodes,
  2,146 edges before final prose corrections).
- Local link/anchor scan: PASS, 201 links before final prose corrections.
- `git diff --check`: PASS.
- ADR and Specification diff: empty, as explicitly requested.
- `ruby scripts/validate-governance.rb`: **FAIL, 31 source-RFC status errors**.
  Every error is `ADR source RFC must be approved` for references to the four
  explicitly reopened RFCs. The validator checks the current RFC status, not its
  preserved approved revision. This is a known consequence of the requested
  draft workflow, not successful validation or an ADR revocation. The validator,
  ADRs and Specs have not been altered to suppress it. Reconcile this historical-
  revision workflow in governance before treating the repository gate as passing;
  restoring approved status without human acceptance is not an available shortcut.

No Swift source changed, so no Swift formatter or runtime test gate was run.
Public consumer builds, normalizer equivalence, target teardown and resource
proof remain unexecuted. No new approval, ADR acceptance, implementation, commit,
publication, deployment or flashing was performed.

Focused rereview also separated F-04d capture-revision exhaustion (analyzer
quiescence, reserved failure attempt, no residual policy) from runtime/sequence
exhaustion, and made F-01b allowed-versus-selected policy explicit. Ordinary
business failure examples no longer conflate normalized operationalFailure.
A proposed first-screen test distinguishes A's pre-admission capability rejection
(B still selectable) from failure of an admitted initial root (fresh Host required).

## Final review disposition

GPT-6.2 Astra High's final read-only verdict: **ready for human approval
consideration within the reviewed scope**. Earlier failure-table and borrowed-
backing findings are addressed. All four companions preserve the prior design
text and separate their owner amendments. This is review evidence, not human
RFC approval or ADR acceptance. Q01 mapping and Q03/Q04 amendments are submitted
for owner/maintainer review; Q06/Q07 remain unverified empirical gates.

Final checks: 201 local links/anchors PASS; RFC-013 template headings complete;
authority graph PASS (221 nodes, 2,146 edges); whitespace diff PASS; ADR/Spec diff
empty. The 31 governance source-status errors described above remain open.
Checkpoint: requested document update complete; next human action is review of
RFC-013 plus the four companion drafts, with ADR revision reserved for acceptance.
