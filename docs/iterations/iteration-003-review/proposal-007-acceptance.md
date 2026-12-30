# PROPOSAL-007 Acceptance — 2026-10-05

**Current handoff — 2026-10-09:** Iteration 2 is closed; iteration 3 owns
runtime/memory/efficiency and iteration 4 owns external integration. PROPOSAL-007
is accepted and RFC-013 remains draft. Use the [current plan](memory-efficiency-plan.md);
the dated observations and former next steps below are historical context.

Eugene explicitly accepted the presented
[PROPOSAL-007: External Application and Backend Integration](../../proposals/proposal-007-external-application-integration.md)
on 2026-10-05 with this instruction:

> Yes, I approve it. Please update this document and all dependent documents, including iteration zero zero three spec.

The reviewable draft and preparation study were presented in commit `995696d4`.
That presentation supplied human consideration of the draft; this instruction
supplies explicit acceptance. The recorded status is now `accepted`, with the
same problem, users, scope and EI-001–005 outcomes.

## Effect and Remaining Gates

The investment gate is complete. RFC design may compare the smallest coherent
package/access/host/backend decision cluster while EXP-002 continues its bounded
feasibility study. The feature remains at `proposal` until an RFC is registered.
No RFC, ADR, Specification or ready implementation plan exists for this new
feature yet. Existing accepted ADRs and implemented Specifications continue to
govern their owners.

The requested iteration document is the numbered
[ITERATION-003 scope](../iteration-003-dev-ux-improvement.md). Its revision 2,
approved status, original [scope approval](scope-review-and-approval.md),
IT-AC-001–005, consumer, matrix, exclusions and open closure are unchanged.
This is a status and traceability update, not a scope amendment or a new
implementation Specification.

FW-016 and FW-030 remain promoted with reciprocal Proposal links. EXP-002 remains
active; SPIKE-014 remains completed with its original compile/access results and
limitations. Full consumer execution, finite observable/Canvas adaptation,
matched setup/resource controls, contract review and implementation gates remain
open. The captured baseline, logs, hashes and historical scope review are
preserved.

## Dependent Documents

- [Proposal index](../../proposals/README.md) and [feature manifest](../../features.yaml)
- [Iteration index](../README.md) and [ITERATION-003](../iteration-003-dev-ux-improvement.md)
- [EXP-002](../../explorations/exp-002-backend-and-application-integration-shapes.md) and [backend inventory handoff](../../explorations/exp-002/backend-foundation-inventory-2026-10-05.md)
- [Preparation and triage](../../explorations/exp-002/preparation-2026-10-05/README.md) and [consumer study](../../explorations/exp-002/preparation-2026-10-05/consumer-study.md)
- [FW-016](../../future-work/fw-016-post-mvp-package-distribution-topology.md), [FW-030](../../future-work/fw-030-application-integration-experience.md) and [SPIKE-014](../../spikes/spike-014-external-consumer-access-baseline.md)

These current handoffs now identify the accepted Proposal and the remaining
RFC/ADR/Spec gates. Historical draft-stage observations remain identified as
history. Existing architecture and implementation Specifications require no
contract amendment merely to record investment acceptance.

## Validation

`scripts/validate-governance.rb` and
`scripts/governance/build-authority-graph.rb --check` passed: 175 nodes,
1,759 edges, 7 features and 68 lifecycle artifacts. All 220 local Markdown
links in changed/new documents resolve, and `git diff --check` passed.
This documentation update does not recapture compiler or hardware evidence.

## Revision Acceptance — 2026-11-28

Eugene explicitly accepted the current Proposal revision:

> please mark proposal 007 as accepted and commit

This accepts the configured Host obligations, review against all ten roles,
EI-006–008 and the revised resource policy. Numerical consumer ceilings are
deferred until representative workloads, controls and instrumentation exist;
declared reservations and finite zero-heap Static execution remain required.
The Proposal records the accepted revision and preserves the original baseline
above. RFC design is authorized; RFC, ADR and Specification gates remain separate.
The feature manifest retains its existing decision stage and ITERATION-004
delivery assignment.


## Revision acceptance — 2026-12-27

Eugene explicitly approved the three Static targets for
[PROPOSAL-007](../../proposals/proposal-007-external-application-integration.md),
[ITERATION-004 revision 15](../iteration-004-backend-and-application-integration.md)
and [ITERATION-005 revision 3](../iteration-005-authoring-and-storage-assessment.md).
The scope includes porting Pi 1 and withdrawing the previous binding repair.
The prior matrix remains in the historical record at `7fdf9549`.
No change to an accepted ADR or approved Specification follows from this approval.

## EI-003 amendment — 2026-12-27

Eugene explicitly approved option C for [PROPOSAL-007](../../proposals/proposal-007-external-application-integration.md#success-criteria)
and [ITERATION-004 revision 16](../iteration-004-backend-and-application-integration.md#revision-and-approval-history):

> да, все так. фиксируй вариант C, не надо сравнивать со старой имплементацией - она была, мягко говоря, не production-ready

The earlier criterion at `163c8e0e` required both counts to decrease on
every target. The prototype was unsuitable as a production reference.
The maintainer chose direct checks of application and integrator duties
on all three Static targets. No reconstruction of the earlier setup is due.
[Q07](../../rfcs/rfc-013-external-application-and-backend-integration.md#client-setup-and-adapter-replacement)
records the proposed checks. Analyzer behavior, resource and timing
requirements remain in force. Approval covers the criterion change only.

## Effective capabilities amendment

On 30 December 2026 Eugene explicitly approved replacing the same-Host
A/B/C check in [PROPOSAL-007](../../proposals/proposal-007-external-application-integration.md#evidence-for-each-host-obligation)
with different application requirements on one fixed stack configuration.

> Да. С A запуск отклоняется, с B и C стек сообщает о перерисовке и запускается

The prior [configured Host obligations](../../proposals/proposal-007-external-application-integration.md#configured-host-obligations)
at `d6678549` aimed to preserve unrelated UI after local rejection. This
would leave a declared use unsupported and require handling a later attempt
to display it. Now every declared need must be covered before activation,
including needs in conditional UI. The stack reports a permitted substitution
without requiring a client decision. A strict requirement still fails setup
if it cannot be met.

[RFC-013 Q04](../../rfcs/rfc-013-external-application-and-backend-integration.md#declared-needs-and-setup-outcomes),
RFC-002, RFC-006 and the [review cases](../../reviews/rfc-013/q04/README.md#проверка-наборов-требований)
carry the change through REQ-12, C04, T05 and R6-08. This acceptance changes
the Proposal example and evidence only. Iteration scopes, RFC approval,
accepted ADRs, approved Specifications and implementation gates are unchanged.
