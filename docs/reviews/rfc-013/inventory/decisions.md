# Decisions to bring to the maintainer

[Inventory](README.md) · 30 December 2026 · review questions at `67a94de6`

These are open distinctions found while connecting the catalogues. Recommendations are analysis only. The [RFC register][q] remains canonical. No earlier decision is withdrawn. D01 concerns the intended scope. D02–D05 need owner input if the alternatives affect the guarantees below. A local contract check could settle some without a new architecture choice.

## D01

**What independent use of Backend must I4 demonstrate?** C09–10, U05. The [direct offer][offer] and [reusable raster path][common] allow the output owner to work without interpreting UI or application semantics. [Discovery §25.4 and §25.7][discovery] identify a stronger standalone composition gap. A vendor exercising a region writer through two transports and a non-GiftUI producer wanting a complete independent Backend are different consumers.

| Option | Value | Cost or limitation |
| --- | --- | --- |
| A · Keep the required demonstration at the Host and adapter boundary | Matches EI-002/007 and I4-AC-002 directly. | A passing integrated session can conceal a dependency on Host-specific construction. |
| B · Also check the endpoint with a compatible producer outside Host coordination, under the same owner prerequisites | Tests independence of output, health and last access. Can use an owner fixture without promising a public standalone product. | The fixture must supply valid limits, facts, resources and authority. It does not prove external construction. |
| C · Promise a separately consumable public Backend | Addresses an independent graphics client directly. | Requires a concrete consumer, provisioning, validation, activation and retirement boundary and delivery review. Neither public split nor proof is currently established. |

**Recommendation.** Keep A as the delivery baseline. Use B to examine independence when reviewing the participant contracts. Clarify the intended strength before U05. Escalate C only if an actual independent consumer is required. Do not infer a new package or a second framework bootstrap.

## D02

**How does the product know an unused assembly has released its loans?** C02b/C03/C05/C11, U02–04. [Construction][construct] can bind reserves and expose loop-specific operations. A firmware owner may then [decline startup][decline], or the device grant may expire before the call. Active-session stop is inapplicable. [SPEC-015 testing][tests] already calls for idempotent teardown from every instance state. The missing detail is the public trigger and completion evidence for this case.

| Option | Value | Cost or limitation |
| --- | --- | --- |
| A · Make the enclosing ownership scope responsible for retiring unused bindings | No extra active-session transition. A preset can hide cleanup. | Must prove a deterministic scope exit, callback drain and visible point of reuse, including external operations and early exits. |
| B · Let the product explicitly end an unused assembly | Gives arbitrary external loops a clear release point. | Requires rules for omitted, repeated or competing calls and their relationship to activation. |
| C · Acquire all live access only at startup | Shrinks the inactive lifetime. | Cannot simply move mandatory construction checks or reserves into activation. Any change to that handoff reopens C02. |

**Recommendation.** First test A against the supported runner and the explicit firmware path. Require a demonstrable last-use point in both. Consider B if the caller cannot otherwise identify it. Resolve before closing C02/C11. The Swift representation can wait. This is separate from cancelling an in-progress start.

## D03

**Where can a pre-publication mutation report its effect?** C05/C06a/C07b, U01. An Analyzer subscription immediately delivers capture and acquisition state. A later update can reach the first seal before any UI location is live. [Q01.2][initial] applies queued work before candidate discovery. [SPEC-013][cycle] also places mutation first, while [SPEC-010][reports] requires reporting observable change through a valid owner. A stale report cannot substitute for successful invalidation.

| Option | Value | Cost or limitation |
| --- | --- | --- |
| A · Use a consistent client snapshot up to an explicit boundary, then normal admitted updates | Straightforward when no change has yet been admitted. | Needs an exact cutover and coverage of immediate callbacks. Cannot absorb already accepted facts, lose their time or delay them across the first seal. |
| B · Preserve ordinary admission and define the valid pre-publication destination and report semantics | Directly exercises the selected draft behavior. Keeps the application subscription independent of UI observation. | Requires owner agreement on access, change tracking, failed derivation and stop with zero frames. No extra mutation path or implicit live UI location may be assumed. |

**Recommendation.** Review B first for admitted work. Keep A for initial content that has never been admitted. Test two immediate deliveries, one arrival after seal, discard and early stop. Close before affirming C05–07. Do not move the first frame back into activation. The client, Runtime and observation owners need to agree on this boundary.

## D04

**What makes a new fact actionable while output is blocked?** C06b/C07a/C10b, U03. [SPEC-009][wake] signals an empty-to-nonempty transition. Backpressure can leave a presentation wake outstanding. A loop can be waiting for readiness when a new state change joins those reasons. A second transition cannot be assumed. The [scheduler][notify] must preserve demand without spinning. Analyzer additionally has its own service window under [SPEC-015][pacing].

| Option | Value | Cost or limitation |
| --- | --- | --- |
| A · Reconsider all accumulated reasons at the next already guaranteed turn | Simple when a real bounded turn exists, with no second Runtime wake owner. | A loop waiting indefinitely for a display cannot promise a separate admission deadline. |
| B · Require integration evidence that newly actionable UI work changes the relevant wait when needed | Supports idle event-driven operation and independent device progress. | Requires a race-free binding and a way to distinguish unserviceable output from newly actionable facts. A duplicate Runtime queue would violate the boundary. |

**Recommendation.** Verify A where guaranteed, B where no existing turn suffices. Decide the necessary observable progress guarantee with the scheduling and Runtime owners before closing C06/C07. First try a busy target, a later accepted fact, no other event and then urgent shutdown. Check eventual service separately from a product-specific time bound. No universal timer, FPS policy or new signal is selected.

## D05

**Which action target is sufficient for a client with only local state?** C07b/C08, U01. A hobbyist's interactive settings view needs neither acquisition nor a repository. [ADR-033][action] binds the current finite action domain and handler to one structurally owned Analyzer root. The [application independence direction][local] excludes placeholder domain dependencies. A source-free screen may still require pointer input.

| Option | Value | Cost or limitation |
| --- | --- | --- |
| A · Check whether the existing bounded identity and single-target rules can serve a client-defined local state owner | Retains a narrow dispatch and lifetime proof and tests actual independence. | Requires showing what is targeted and how its generation is invalidated without a dummy model. May be insufficient for local-only behavior. |
| B · Distinguish local dispatch from dispatch to a supplied model at the semantic boundary | Can preserve local behavior if the existing model contract cannot express it. | Requires separate reasoning about enabled state, stale action generations and failure effects. Risks duplicating dispatch rules. |

**Recommendation.** Test A with a single local action and a stale release after replacement. If it requires an artificial domain object, bring B back to the maintainer. Resolve the semantic limit before U01. Multiple handlers, language extensions and the [later authoring work][author] need no decision here.

## Matters already directed or reserved for owner review

- [Two current contract inconsistencies](reconciliation.md#current-authority) need formal owner resolution. Q01.3 and Q04 already have working answers. Repeating the preference questions would not amend the Specifications.
- For C04, verify where per-alternative capacity and joint checks enter the ordered validation, including a bad mandatory workload together with an endpoint mismatch. Preserve the already selected order where specified. If requirements force competing priorities, present that concrete pair for decision. No automatic search is assumed.
- For C08/C10, ask each target what evidence can identify an eligible revision during partial writes, after a fault and on reconnect. Unknown eligibility already gates input. Which physical observations are possible is an evidence question.
- For C12, map mandatory containment, allowed product actions, owner-local evidence and no-call cases under I4-08. Escalate only if the resulting public distinctions lose an existing guarantee.
- For U08–10, establish what real evidence is obtainable before considering an [FW-069][fw] trigger. No current consumer justifies designing a general projection, notice transport or scrolling component in this pass.

[q]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#open-questions
[offer]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#direct-frame-offer
[common]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#common-coordination-and-raster-specific-composition
[discovery]: ../../../discovery/giftui-host-architecture-working-paper-v17.md
[construct]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#public-assembly-operation
[decline]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#stop-intent-during-startup
[tests]: ../../../specs/spec-015-host-configuration.md#testing-requirements
[initial]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#initial-state-and-observation
[cycle]: ../../../specs/spec-013-runtime-profiles.md#run-cycle-coordination
[reports]: ../../../specs/spec-010-observable-reference-state.md#reports-and-publication
[wake]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#wake-requests-and-pending-presentation
[notify]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#scheduler-notification
[pacing]: ../../../specs/spec-015-host-configuration.md#opportunity-and-pacing
[action]: ../../../adrs/adr-033-bounded-application-actions-and-model-target-dispatch.md#decision
[local]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#application-independence
[author]: ../../../rfcs/rfc-016-observable-model-authoring-api.md
[fw]: ../../../future-work/fw-069-capability-inspection.md
