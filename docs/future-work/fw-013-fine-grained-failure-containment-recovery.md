---
id: FW-013
feature: giftui-mvp-architecture
title: Fine-Grained Failure Containment and Recovery
status: captured
authors:
  - Yauheni Lychkouski
created: 2026-08-19
updated: 2026-12-29
source:
  - RFC-005
  - RFC-013
  - ADR-014
related_future_work:
  - FW-010
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-013: Fine-Grained Failure Containment and Recovery

## Observation / Opportunity

RFC-005's proposed MVP direction deliberately uses a conservative portable
distinction: a failure is either proven contained to its reported affected
scope or safety is not proven for that scope. Unknown and richer
profile-specific values take the conservative meaning. Straightforward
operation, cycle, frame, integration, and runtime scopes avoid making static
targets carry a detailed severity or recovery taxonomy.

Future requirements may justify finer affected scopes, recoverable
invariant-violation subclasses, before-effect rejection or deferral for more
reentrancy cases, condition-specific continuation, or another bounded recovery
mechanism. Such refinement must preserve RFC-004 publication and handoff
boundaries and must never reinterpret an unknown condition less safely.

**Scope clarification · 29 December 2026.** The draft
[RFC-013 Q02 decision](../rfcs/rfc-013-external-application-and-backend-integration.md#public-lifecycle-entry)
covers a public call rejected before it reaches an owner. Relaxing the
response to an internal reentrancy violation remains deferred here.
Existing owner containment rules continue to apply.

### Host recovery options

On 27 December 2026 the maintainer chose ordinary frame handling and
mandatory containment for [RFC-013 Q01.1](../rfcs/rfc-013-external-application-and-backend-integration.md#frame-failures-and-containment).
Recovery design remains deferred. Investigate partial display updates
first for the affected stack under [FW-010](fw-010-backend-transport-submission-retry.md).
Revisit the following options independently.

| Question | Existing enablers | What would justify investigation |
| --- | --- | --- |
| Does a failure before the first publication need different handling? | Frontend knows which publication survived. Tests can observe activation, publication, handoff and input eligibility separately. | A supported application cannot reach a usable screen under the ordinary rule and a safe initial recovery action would change that outcome. Compare the same fault after publication. |
| Would richer recovery decisions help across subsystems? | Owners already retain exact failure causes, mandatory effects, scope and progress. Service scheduling and controlled completion can exercise delayed work. | A named fault cannot be resolved locally, or measurements show that repeated work or full restarts cost significant latency, energy or memory. Compare the smallest owner-local optimization with a bounded coordinated alternative. |

Keep the current Host free of speculative recovery states and callbacks.
Any candidate must preserve at-most-once effects, last access, Static bounds
and mandatory shutdown. Review the affected owner contracts before adoption.

## Why Deferred

The Signal Analyzer and four MVP validation configurations do not require
continued operation after an invariant violation that cannot already prove
containment. A finer taxonomy would require additional state, policy, fault
fixtures, static representation, and cross-profile equivalence rules without
changing required MVP behavior. Rollback, nested semantic execution, and
specialized recovery could also weaken at-most-once effects or complete
publication if introduced without concrete evidence.

## Potential Value

- Continue a component or runtime after a fault that later evidence proves is
  safely isolated more narrowly than the conservative MVP scope.
- Distinguish more recovery choices without exposing platform-specific details
  to portable policy.
- Improve availability for a future product with an explicit recovery
  requirement and a measured resource budget.

## Current Non-goals

- No finer severity, containment, or affected-scope catalogue is added to MVP.
- No invariant violation is treated as recoverable without a contract and
  fault-injection evidence proving containment before publication or handoff.
- No rollback, nested action dispatch, recursive rendering, unbounded retry,
  or profile-specific weakening of portable safety is authorized.
- This item does not change RFC-004 transaction boundaries, RFC-005 policy
  ownership, or current Signal Analyzer behavior.

## Revisit Triggers

- A [Host recovery case](#host-recovery-options) meets its stated condition.
- An accepted product or target requirement cannot meet its availability goal
  because the conservative MVP rule quiesces a component or runtime that could
  be proven safe to continue.
- Fault-injection evidence across supported targets proves a named
  reentrancy or forbidden-phase mutation is rejected or deferred before any
  affected state, publication, action, or handoff effect.
- At least two supported components need the same finer affected scope or
  recovery distinction and can demonstrate bounded RAM, stack, code-size, and
  runtime cost on the constrained target.
- An approved Specification needs a recovery behavior that cannot be expressed
  as contained operation/cycle/frame/integration handling under RFC-005.

## Disposition

Captured outside MVP. When a trigger occurs, promote to an Exploration if the
containment proof, taxonomy, or resource cost still needs evidence, or to a
Proposal if GiftUI is ready to evaluate a broader availability investment.
Any architectural or contractual change must pass the normal RFC, ADR, and
Specification gates.

## References

- [Q01.1 review](../reviews/rfc-013/checkpoint-6/lifecycle.md#q011--ошибки-кадра)
- [RFC-005: Failure and Diagnostics Propagation Architecture](../rfcs/rfc-005-failure-diagnostics-propagation.md)
- [RFC-004: Run Cycle and Frame Transaction Architecture](../rfcs/rfc-004-run-cycle-and-frame-transaction.md)
- [GiftUI MVP Scope](../iterations/iteration-001-mvp.md)
