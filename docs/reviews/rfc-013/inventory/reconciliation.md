# Evidence, conflicts and consolidation register

[Inventory](README.md) · Stage 1 at `67a94de6` · 30 December 2026

**Not ready for approval.** This is a preliminary register for contract work. It does not choose between conflicting normative texts, perform the full stage 6 audit or assign approval. The [owner questions][open] and [review history](../README.md) record the draft direction. Later dated decisions clarify a draft. They cannot change an accepted ADR or approve a Specification.

## Current authority

Two discrepancies affect what an implementation would return today. Keep dependent changes blocked pending explicit owner resolution. Review the actual text on both sides before changing tests.

| ID and severity | Governing text and distinguishing case | Draft direction and required resolution |
| --- | --- | --- |
| G01 · Blocking conflict for C09/C12 | [ADR-010][handoff] and [SPEC-009 endpoint][endpoint] preserve acceptance after irreversible effects. [SPEC-009 exhaustive normalization][norm] only pairs acceptance explicitly with complete production. [SPEC-014][raster] requires acceptance for every post-transfer body outcome, including a retained producer failure. A producer can fail after a submitted prefix. | [Q01.3][offer] distinguishes incomplete production with and without transfer in the same offer result. Preserve exact owner error, commit once after transfer and contain the runtime. Compare a spurious acceptance and valid zero-damage acceptance. Execution, Backend and failure owners must reconcile the table, [SPEC-013 opacity][opaque], health routing and two-byte result ceiling before relying on that distinction. |
| G02 · Blocking ambiguity for C04/C12 | [SPEC-004 Behavior][behavior] checks producer before workspace and points to policy when every technical path is disallowed. [Error Handling][errors] ranks workspace before producer and raster capacity before policy. Test insufficient workspace plus producer mismatch, then full output one byte short plus a technically viable but forbidden tile. | [RFC-006 mixed failures][mixed] follows the ranked reasons for constructible inputs. The [Q04 study](../q04/README.md) supports that reading. Capability owner to reconcile both clauses and fixtures under approval. Raw input failure remains a separate boundary. |

## Where the target differs from existing ownership

These are migration candidates or evidence needs. Most have a settled working direction. They are **not additional votes on Q01–Q07**. The first six rows block adoption of the affected contract changes. The remaining rows separate feasibility and qualification from design.

| ID | Current owner or assumption | Target, missing proof and next review |
| --- | --- | --- |
| G03 · Construction | [ADR-038][graph] and [SPEC-015 construction][construction] require exactly 18 records, one per role, and graph-first rejection. | [Q03](../q03/coverage.md) uses concrete composition. Map every real input, callback, origin and permitted dependency. Revisit failure order, actual binding checks and tests. The import DAG under ADR-008 and the four raster contributors survive. No dummy roles. |
| G04 · Client and lifecycle | [ADR-001][app], [ADR-027][facts] and [SPEC-015 activation][activation] tie application wiring and first candidate to the target host. [Teardown][retire] includes stopping source delivery. | Product owns application services and subscriptions. UI activation precedes ordinary frames. Reconcile [first observation][initial], first-root failure and the unused assembly with SPEC-001/009/010/013/015. Preserve closure of UI routes even if acquisition continues. See D02–03. |
| G05 · Input and actions | [ADR-033][action], SPEC-009/011/014/015 require physical provenance in the current path, a pointer binding and bounded dispatch for the Analyzer root. | [B10/B16][modeled] proposes modeled eligibility on the test surface only. Qualify observation, seal, dispatch and reconnect. A pointer-free or Input-free profile still needs explicit owner work. Independence of Platform Execution does not establish such support. See D05. |
| G06 · Pacing and failures | [SPEC-015 pacing][pace] binds service windows and the current attempt rule. [ADR-015][policy], [SPEC-003][residual], [SPEC-013][mutation] and [SPEC-015 routing][routing] require policy and exact configured rejection transport. | [Q01–03](../checkpoint-6/lifecycle.md) move scheduling to product, timing to consumers, client causes to client code and product choices after safe return. Map [F-01–06][failure], nine contexts and explicit no-call cases under I4-08. Preserve ADR-012 pacing, scope, attempt limits and real progress. See D04. |
| G07 · Public access | [ADR-008][dag], [SPEC-002][portable], [SPEC-005][text] and package-only integration seams constrain independent use. [ADR-036][model] distinguishes generated schema and authored source. | [RFC-002][public] and [RFC-003][assets] propose focused access. Verify which declarations the external UI, executable, source bridge, adapter and generated code each need. Check no private imports, leaked transitive types or weakened asset identity. D01 distinguishes external adapter from whole Backend. |
| G08 · Static matrix | [ADR-006][profiles] and [ADR-026][equiv] preserve profile equivalence. SPEC-013/015 have multiple profiles and four presets. [I4 revision 16][i4] selects three Static integrations. | Use the [transition record][port] for affected SPEC-001–015 owners and the Pi port. Keep runtime-derived identity and behavior. [I4-11 and I4-AC-014][prep] include retirement of obsolete RFC-015, ADR-039–041 and affected contract material through their owners. Closure of P08 grants no successor proof. |
| G09 · Costs and access | Existing storage assurances cannot be attributed to the new factories. [Q06](../q06/README.md) scopes zero heap to all GiftUI work, including preparation, failure, bridges and destruction. | I4-06/AC-007 require actual access, alias, callback, stack and last-use proof for each route. Apply [CC-01/02/04][cleanup] to validated inputs, traversal forwarding and descriptors. Independent external costs remain unknown where unmeasured. Keep target budgets and I4-AC-012. |
| G10 · Setup observations | [PROPOSAL-007][obligations] requires capabilities, reservations, target profile and evidence of agreement. A C-only UI can run silently before and after a capability loss. | [Q04 reporting][outcome] preserves observable setup results. [FW-069][fw] leaves general inspection and notice delivery open. Keep unit and probe evidence alongside actual inputs. A quiet log or mere success cannot discharge EI-006. Revisit with the first concrete need. |
| G11 · Physical evidence | [SPEC-014 health][health] and [ADR-033][action] separate operational state and eligibility. A valid memory loan says nothing about write authority. | Target owners must show the exact attestation point and protection against revocation between writes. Check partial output, changed binding and surface handover separately from release. Missing eligibility cannot be fabricated. |

## What the repository currently shows

Baseline for this inventory is `67a94de64e9906bbdd1630df52a42e4ae5c43f7c`. These are source observations and earlier experiments. Their original limits carry forward. The tree comparison from `7fdf9549` to this baseline found no changes under `Sources`, `firmware` or `Package.swift`. Earlier experiments have their own configurations and dates. No new implementation defect or conformance verdict is inferred from draft divergence.

| Location and evidence | What it establishes | Owner and next check |
| --- | --- | --- |
| [Package manifest](../../../../Package.swift), [bootstrap](../../../../Sources/GiftUIHostConfiguration/HostPresetBootstrap.swift), [SPIKE-014](../../../spikes/spike-014-external-consumer-access-baseline.md) | Existing package-level factories and audits do not demonstrate public construction. Manifest still names both runtime paths. | G07–08, I4-01–03. Build clean consumer against selected products and inspect generated and linked dependencies. |
| [Current validator](../../../../Sources/GiftUIHostConfiguration/CheckedMVPHostConfigurationValidator.swift), [client review](../q03/client-composition.md) | Analyzer workload validation, Pi calibration justified by button positions and nRF admission bridge motivate separate checks. No proof that calibration coefficients are wrong. | G03–06, I4-03. Change a client provider without changing workload, then change workload separately. Test panel calibration independent of controls. |
| [Call-count study](../q03/capability-system.md), [factory comparison](../q04/README.md) | Isolated Pi and nRF paths with synthetic audits reached two resolutions. An independent expectation changed with a factory limit could mask 80 → 79. Production startup unmeasured. | G02–03, C02/C04. Verify zero calls on earlier failure, one at the selected stage and rejection of changed actual bindings. |
| [CP4 evidence](../checkpoint-4/evidence.md), [RFC summary][stress] | Memory-sink scaling at 240 → 320 differed by partition. Invalid second run left a prefix despite pre-acceptance failure. Production reachability, visibility and actual device failure remain unknown. | G01/G11, C09–10. Check partition oracle and prefix safety separately from a legal transfer followed by a transport fault. |
| [CP6 R6-11](../checkpoint-6/README.md), [target transition][port] | A final synchronous repository publication during stop can encounter closing admission. Existing harnesses do not prove native window integration, Pi Static or safe embedded completion. | G04/G08–09, I4-AC-004/007/012. Check closure of UI routes, preserve independent device progress and rerun target-specific checks after migration. |

## Consolidation queue

Use Git history to locate amendments. Preserve the reasoning and dates of prior snapshots. The entries below flag text to qualify or align in stage 7, without editing the sources here.

| Earlier reading and location | Later basis and editorial disposition |
| --- | --- |
| [November answers](../maintainer-answers-2026-11-28.md) Q01 and [CP6](../checkpoint-6/README.md) R6-01 treat initial root failure or a busy first offer as failed startup. [RFC-013 F-01a/F-02a][failure] still document the existing contract. | [First frame after startup][first] and [synchronous authority][start], 27–29 December. Preserve current baseline rows with explicit scope. Retire busy-first-start and service-driven activation as target guidance. |
| [CP6](../checkpoint-6/README.md) R6-03/04 and [lifecycle history](../checkpoint-6/lifecycle.md) suggest a policy call, checking stop between registrations or collecting several failures. | `45d86083` and 29 December decisions. First cause per offer, all mandatory effects, exact producer evidence, external response after safe return and product-held stop intent during synchronous start. No collection capacity. |
| [Platform amendment][platform] originally assigned a plan to Core. [Earlier contract cards](../checkpoint-3/contracts.md) can read as if Host owns pacing or one generic wake suffices. | `b15b55e7` and [Q03 platform review](../q03/platform-execution.md). Plan optional in runner, device progress with participants and platform, consumer clocks, distinct UI and shutdown reasons. |
| [CP3 C01–04](../checkpoint-3/contracts.md), [Q03 coverage](../q03/coverage.md) and older manifest comments retain graph, public access or per-screen language. [RFC-013 Q03 composition][composition] still calls constructor dependencies open. | [29 December Q03](../q03/conclusion.md) settles the construction approach and one assembly operation. Keep actual inputs, export closure and Static proof open. The 18-role table maps existing obligations only. |
| [Q05 descriptor alternatives](../q05/README.md) and earlier working descriptor references suggest two objects or a stable ID. | [Effective configuration][config], 27 December. One fully determined object. Private settings opaque, contract facts visible. No ID or label. Distinguish configuration, effective capabilities, observations and release record. |
| The [November handoff](../answers-and-companion-amendments.md) and [Q03 historical study](../q03/capability-composition.md) describe rejecting A in a running Host. [CP3 C04](../checkpoint-3/contracts.md#c04) now says before activation but still speaks of an individual screen. The [Q03 model](../q03/model.md) assigns the choice to the application. | `5c6736ca`, [accepted amendment][amend]. Separate requirement sets. No runtime screen request, partial admission or availability query. The [Q08 row][open] still points to December 27 as latest approval. Retain closure and point to December 30 at consolidation. |
| [RFC-013 Requirements][requirements] and [assembly overview][overview] speak broadly of exposure to tools. [Capabilities Impact][caps] can be read as leaving probe facts unresolved up to activation. | `67a94de6`, [Q04][outcome]. Distinguish evidence obligations from deferred inspection. A required fact is due before its dependent computation or check. An unperformed probe, negative observation and expired grant differ. |
| [CP1](../checkpoint-1/design-intent.md), [December amendment][december], [CP2 REQ-02](../checkpoint-2/mechanisms.md), [CP4 four configurations](../checkpoint-4/stress-tests.md) and [CP5](../checkpoint-5/README.md) retain older criterion lists or setup comparisons. | `197598bb` and `26bf6c34`, [I4 r15–16][i4]. Use three Static targets, direct responsibility checks and no mandatory comparator. AC-008/013 withdrawn, AC-010/011 transferred, AC-014 still required. |
| [Prior module snapshot](../../../architecture/module-dependencies-and-interfaces.md), historical [CP5](../checkpoint-5/traceability.yaml) and [CP6](../checkpoint-6/traceability.yaml) statuses describe their own baselines. | Keep historical records. Route readers to the current inventory, [draft register][open] and actual owner gates. Never treat a legacy test count or a resolved draft direction as qualification. |

## Deferred boundaries

[Existing follow-up work][deferred] covers frontend extension and replacement, capability families, automatic search, live reselection, common settings, resource policy, broader recovery, extra failure reporting, asynchronous start and cancellation. [RFC-007](../../../rfcs/rfc-007-delegated-services-architecture.md) remains paused. [FW-068](../../../future-work/fw-068-raster-operation-coverage.md) retains any future raster reduction. Revisit [FW-069][fw] on a supported substitution, an actual comparison consumer or insufficient upgrade evidence. No new future mechanism is required by this inventory. Keep D01–05 and the active evidence gaps visible.

[open]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#open-questions
[handoff]: ../../../adrs/adr-010-synchronous-one-shot-frame-handoff.md
[endpoint]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#one-shot-frame-endpoint
[norm]: ../../../specs/spec-009-execution-cycle-and-frame-handoff.md#error-handling
[raster]: ../../../specs/spec-014-backend-integration.md#offer-reservation-and-consumption
[offer]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#direct-frame-offer
[opaque]: ../../../specs/spec-013-runtime-profiles.md#backend-requirements
[behavior]: ../../../specs/spec-004-capability-contribution-and-resolution.md#behavior
[errors]: ../../../specs/spec-004-capability-contribution-and-resolution.md#error-handling
[mixed]: ../../../rfcs/rfc-006-capability-system-architecture.md#q04-mixed-failure-precedence
[graph]: ../../../adrs/adr-038-construction-graph-and-operational-contracts.md
[construction]: ../../../specs/spec-015-host-configuration.md#construction-and-validation
[app]: ../../../adrs/adr-001-signal-analyzer-application-boundaries.md
[facts]: ../../../adrs/adr-027-bounded-presentation-fact-admission.md
[activation]: ../../../specs/spec-015-host-configuration.md#activation
[retire]: ../../../specs/spec-015-host-configuration.md#operational-state-and-teardown
[initial]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#initial-state-and-observation
[action]: ../../../adrs/adr-033-bounded-application-actions-and-model-target-dispatch.md
[modeled]: ../../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#modeled-presentation-in-tests
[pace]: ../../../specs/spec-015-host-configuration.md#opportunity-and-pacing
[policy]: ../../../adrs/adr-015-layered-failure-disposition.md
[residual]: ../../../specs/spec-003-failure-outcomes-and-containment.md#residual-policy-seam
[mutation]: ../../../specs/spec-013-runtime-profiles.md#shared-pipeline-failure-and-mutation-seam
[routing]: ../../../specs/spec-015-host-configuration.md#error-handling
[failure]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#failure-case-disposition-for-public-review
[dag]: ../../../adrs/adr-008-module-dependency-graph-and-package-topology.md
[portable]: ../../../specs/spec-002-portable-foundation.md#public-contract
[text]: ../../../specs/spec-005-text-resources.md#module-contract
[model]: ../../../adrs/adr-036-scoped-model-access-and-bounded-ownership.md
[public]: ../../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#public-assembly-and-integration-boundary
[assets]: ../../../rfcs/rfc-003-deterministic-text-rendering-architecture.md#external-exact-resource-binding
[profiles]: ../../../adrs/adr-006-shared-semantics-runtime-profiles.md
[equiv]: ../../../adrs/adr-026-profile-equivalent-bounded-observable-state.md
[i4]: ../../../iterations/iteration-004-backend-and-application-integration.md#success-criteria-and-validation
[port]: ../q06/static-runtime.md
[prep]: ../../../iterations/iteration-004-backend-and-application-integration.md#preparation-before-host-implementation
[cleanup]: ../../../iterations/iteration-004-backend-and-application-integration.md#contract-cleanup-after-iteration-003
[obligations]: ../../../proposals/proposal-007-external-application-integration.md#configured-host-obligations
[outcome]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#declared-needs-and-setup-outcomes
[fw]: ../../../future-work/fw-069-capability-inspection.md
[health]: ../../../specs/spec-014-backend-integration.md#operational-health-and-input-eligibility
[stress]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#evidence-from-the-december-stress-tests
[first]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#first-frame-after-startup
[start]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#startup-authority-and-service
[platform]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#platform-execution-amendment--2026-12-23
[composition]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#q03-composition-decision
[config]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#composition-inputs-and-effective-configuration
[amend]: ../../../iterations/iteration-003-review/proposal-007-acceptance.md#effective-capabilities-amendment
[requirements]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#requirements
[overview]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#assemble-once-at-the-application-boundary
[caps]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#capabilities-impact
[december]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#draft-amendment--2026-12-21
[deferred]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#deferred-and-follow-up-work
