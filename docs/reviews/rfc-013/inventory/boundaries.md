# Interaction boundaries and contract backlog

[Inventory](README.md) · Stage 1 only · draft baseline `67a94de6` · [dependency and ownership views](maps.md)

This index asks what each boundary must distinguish before design can close. It adds no API, product or approval. C numbers refer to the current [RFC-013 session contracts][c]. A suffix separates review topics within a card. U numbers are local consumer views of the same obligations. A supplier boundary may need both reviews. An existing internal boundary need not become public.

## Between participants · stage 2 candidates

Arrows identify who supplies information or an operation to whom. For a callback or returned result, see also the [call map](maps.md#runtime-calls). Each last column names an unresolved check, not a passed test. REQ, T and R6 identifiers retain their original [coverage](../checkpoint-5/traceability.yaml) and [review](../checkpoint-6/traceability.yaml) provenance, subject to [later amendments](reconciliation.md).

| Card | Participants and exchange | Boundary to check locally | Trace |
| --- | --- | --- | --- |
| C01a | X01–03, A02–06 → A08 → A09. Typed settings and defaults determine infrastructure. | Fixed versus derived inputs, changed override, unknown mandatory input. Distinguish workload, description and actual grant. | Q05, REQ-01/04/06/07, T01/02 |
| C01b | X03–04 and component suppliers → F03 → A07–08. Declared needs and bounds. | Hidden branch, opaque component, multiplicity and possible overlap. Which guarantees cannot be inferred? | Q03/04, REQ-10/12, T05, R6-08, R6-12 |
| C02a | X11, A10–15 → A17. Prepared facts, capacity and independent constraints. | Pending versus negative probe, lost grant, side effects on failed probe. First applicable rejection before live construction. | Q03/04/06, REQ-10/11/13/15, T03/05/06 |
| C02b | A17 → A24–26 → A27–28 and E01. Checked inputs, actual participants and both access routes. | Same-looking device or second factory expectation differs. Who can retire a successful but unused assembly? | Q02/03, REQ-16/24, T03/07, R6-06, R6-09 |
| C03a | A11–14 ↔ F05, B05–09, I01–04 and E05. Requirements, suitable reserves, loans and last access. | Simultaneous peak, alias, callback lifetime, placement, unknown external cost. Preserve authority on refusal and failure. | Q06, REQ-08/13/14/24/25, T06/15/16, R6-13 |
| C03b | A15 → F09–12, B02–04. Exact assets and permitted reads. | Same size, different identity. Failed activation or late raster read determines retention. | Q03, REQ-15, T05/06 |
| C04a | F12, B01, B05–06 and resource policy → A19 → A20 → A21. Single stack resolution. | Preserve four raster contributions and five required operations. Distinguish earlier failure from one resolver call and later endpoint mismatch. | Q04, REQ-10/11, T03/04, R6-09 |
| C04b | A07–08, A21 and variant evidence → A22 → A23, A29. Joint eligibility, fixed choices and outcomes. | Semantic and capacity evidence for the same variant. Reject strict hidden use, report allowed fallback, reject over-budget fallback. | Q04, REQ-12, T05, R6-08 |
| C05 | X01 or E10 → E03–05 → participants. Start authority, effects and single activation result. | Registration installs callback then fails. Early signal, concurrent intent to stop, success followed by zero frames. | Q01/02, REQ-16, T07/08, R6-01, R6-04, R6-11 |
| C06a | X04, X08, I04 and UI observation → E15–16. Snapshot, bounded facts and invalidation. | Two immediate deliveries around first seal, full queue, discarded first candidate, final client callback. | Q01/03, REQ-17/18/19, T09/10, R6-10, R6-11 |
| C06b | E13 → E14 → E09 → E07–08. Runtime wake, work reasons and scheduling. | Busy output with an outstanding wake, then new state. Preserve shutdown even during sleep or queue saturation. | Q01–03, REQ-17/18/23, T09/11/16 |
| C07a | E07–10 → E03, E06 → E16. Authorized call, admission and outcome. | Stale context, nested call, device-only access, grant and shutdown race. No early acknowledgement. | Q01–03, REQ-17/18, T09/10/16, R6-04, R6-06 |
| C07b | E16 ↔ F06–12, F14–15 ↔ X04, X09. Ordered changes, dispatch, freeze and publication. | Model access before first publication, local action target, replacement and discard. Keep action, mutation and semantic publication separate. | Q01/03, REQ-18/20, T08/13/17, R6-05, R6-10 |
| C08 | I01–02 and B11–12 → I03–04 → E16 → F14–15. Observed eligibility, sequencing and rechecks. | Delayed phase, mixed revisions, changed binding, partial display and cancellation. Dispatch only against valid routing and target. | Q03, REQ-19/21, T04/12, R6-07 |
| C09a | E16–17 → B02 → F12 → B03–04. Offer, bounded production and sink calls. | Zero body calls on busy, no retained stream, ordered clipping and glyph/stroke references. | Q01, REQ-20/21, T08/13/14 |
| C09b | B02–03 and producer → E17 → E16, F14, E18–20. Acceptance, transfer evidence and finalization. | Incomplete before or after transfer, false acceptance, zero damage and combined faults. Who keeps which fact after reset? | Q01, REQ-20/21/22, T13/14/17, R6-02, R6-03 |
| C10a | B04–07 → B08–10 → B11. Pixels, region boundaries, bridge, completion and release. | Invalid suffix after valid prefix, padded rows, partition changes, failed first transfer, two transports. | Q02/03/06, REQ-05/08/09/21, T04/14/15/18/19, R6-14 |
| C10b | E12, A28, I01, B11 ↔ X11 and platform. Readiness, progress, eligibility, health and last access. | Autonomous, callback and polling bindings while idle or stopping. Keep required completion independent of the UI queue. | Q02/03, REQ-17/21/24, T11/15/16, R6-06 |
| C11 | X01 or detecting owner → E23 → E06, E24 ↔ route and loan owners. Shutdown and quiescence. | Stop during action, simultaneous terminal fault, unavailable loop, callback in flight, second bus client and old screen writes. | Q02/06, REQ-16/23/24/25, T07/15/16 |
| C12 | Detecting owners → E19–20 → E21. Separate E22 optional projection. | F-01–06, exact rejection versus client cause, all mandatory effects, safe return and diagnostics off or full. | Q01/02, REQ-22, T07/13/17, R6-03 |
| C13 | V01–05 → ordinary participants → V06. Injection and observation. | Capture and release before modeled eligibility. Old test control, physical gate rejection and first divergence. | Q03/05, REQ-03/26/27, T01/12/18, R6-07 |
| C14 | A30–32 ↔ X13. Build, evidence applicability and release authority. | Changed foreign archive, unchanged preset name, verified override, limits of a support claim. Outside runtime. | Q05/06, REQ-07/29/30, T02/19 |

The controller example in [Q04](../q04/README.md) compares **fresh assemblies on fixed configuration inputs**. A+B+C fails for required hardware scroll, B+C reports redraw and runs only if jointly admissible, C alone needs no scroll. It checks C01b/C04b without introducing screen admission or a scroll API. [FW-069](../../../future-work/fw-069-capability-inspection.md) leaves delivery and public inspection for demonstrated consumers.

## Consumer views · stage 3 candidates

[Role numbers][roles] distinguish audiences rather than permission levels. Consumer checks exercise public dependencies and documented inputs only. Some obligations concern documentation or evidence instead of a callable interface.

| View | Consumer and scenario | What to identify, and where the boundary stops | Related cards and outcome |
| --- | --- | --- | --- |
| U01 | Hobbyist, UI and application author (R02–04) | Portable root, state, actions, needs and missing bounds. Keep application collaborators, navigation and business errors local. | C01/04/06/07/12 · EI-001/003/004 |
| U02 | Application integrator or preset user (R02–05, R10) | Public products, prerequisites, preset defaults, overrides, setup outcomes and inactive lifetime. No handwritten framework offsets, private imports or second bootstrap. | C01–05/11 · EI-001/003/005, Q07 |
| U03 | Firmware, native loop and runner author (R05/10) | Start authority, notification, scheduling, serialized service, scoped participant operations, permitted responses and completed stop. No general session internals. | C05–07/10–12 · EI-003/004 |
| U04 | BSP, board vendor and porter (R05/07/10) | Existing handles, initialization rights, service grants, arbitration, reserves, transport injection and compatibility checks. No implicit device access or general allocator API. | C01–03/10/11 · EI-006/007 |
| U05 | Display and component vendor, bridge author (R05/06) | Replace display through supported raster path, declare contributions, transfer behavior, copies, completion context, failures and cleanup. Separate independent Backend question [D01](decisions.md#d01). | C02–04/09–12 · EI-002/007 |
| U06 | Input supplier and device integrator (R05–07) | Source binding, calibration, observation provenance, retirement, cancellation and standard wake. No access to semantic dispatch. | C06–08/10/11 · EI-003/006 and Proposal pointer check |
| U07 | Resource supplier and integration author (R04–07/10) | Exact metrics/raster binding, qualified loans, aliases, limits and release. No general asset pipeline or public settings registry. | C02/03/10/11 · EI-003/004 and Proposal resource checks |
| U08 | QA, recording adapter and test runner author (R09, R01) | Same assembly path, scripted inputs, clock where needed, completion, replay and bounded observations without privileged state mutation. | C08–13 · EI-002/004/006 |
| U09 | Product developer, support and diagnostics consumer (R01/04/08/10) | Separate mandatory setup and execution outcomes from optional diagnostics. Identify affected participants, limits and next safe actions without runtime graphics queries. | C02/04/12/14 · EI-005/006 |
| U10 | GiftUI maintainer, vendor, community successor and downstream adopter (R01/04/06–08/10) | Versioned public dependencies, reference combinations, actual support scope, upgrade evidence, release authority and independent adoption. Stable binary ABI unestablished. | C14 and external checks · EI-005–008 |
| U11 | Guide authors and independent readers (R01–03/05/08) | Reproduce app setup and display substitution, record prerequisites and generated inputs. Assess responsibility directly. | REQ-02/28, T20 · EI-003/005 |
| U12 | Release owner and successor (R08/10) | Reproduce checks, exercise transfer of release authority, consume a versioned update. A local rehearsal can provide evidence. | REQ-31/32, T21 · EI-008 |

[EI-006–008][proposal] inform design. They do not automatically add deliveries to [I4][i4]. Tool comparison remains evidence owed. No consumer row creates a new API by itself.

## Suggested order after discussion

1. **Establish authority and last use** across C02b/C03/C05/C11 with U02–04/07. Anchor the scope of U05 before inferring any standalone obligations. Include the unused assembly, failed registration and a blocked completion.
2. **Trace admission and publication** through C05–08 with U01/03/06. Distinguish first model delivery, scheduler grant, Runtime seal, action target and shutdown. Test the outstanding-wake case locally.
3. **Trace output and input together** through C07b/C08–10 with U05/06/08. Include release, physical eligibility and post-transfer failure. Carry C12 through every preceding step, then close the cross-owner outcome map with U09.
4. **Reconcile the facts assembly needs** in C01–04 against these consumers. Include independent endpoint evidence, bounded workload declarations, probe order, access without package privilege and truthful setup outcomes. Recheck U01–07.
5. **Close test, distribution and evidence boundaries** with C13–14 and U08–12, then identify the minimal public dependency closure. Keep platform-specific eligibility and evidence levels explicit.

This order follows the dependency of configuration inputs on actual users of resources and authority. Each step can revise an earlier boundary. Full system review, minimality, migration audit and RFC consolidation remain later stages.

[c]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#session-contracts
[roles]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#design-from-the-role-requirements
[proposal]: ../../../proposals/proposal-007-external-application-integration.md#success-criteria
[i4]: ../../../iterations/iteration-004-backend-and-application-integration.md#success-criteria-and-validation
