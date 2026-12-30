# Composition, capability decisions and resources

[Inventory](README.md) · [RFC-013 review](../README.md) · 30 December 2026 · `67a94de6` · C01–04, C14, with C05/C10–13 lifetime dependencies

This inventory describes the **draft target**. “Required” refers to the indicated
scenario. Each row describes a responsibility, value or boundary. Rows do not
prescribe objects, interfaces or allocations. **All** covers M (macOS), P (Pi 1
ARMv6 Linux) and N (nRF52840-DK Zephyr), each Static. Replacement means a new
checked assembly unless a row concerns release work. A private implementation
choice implies no public replacement right. The arrows below describe inputs
and consumers. The IDs are local references, independent of validation order.

## Choosing an integration

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| A01 · Public products / build boundary / GiftUI and suppliers | Expose focused consumption and extension contracts. Keep portable UI free of platform and Analyzer dependencies. | Maintainers publish versioned exports. Client selects and links only required products. No session state. | Lower owner contracts → portable client via `GiftUI` alone, integration authors via selected products | Required, all. Replace integrations at build time within approved imports. | [EI-001–003][ei], [ADR-008][dag], [RFC-002][public]. Exact export closure and product split open. |
| A02 · GiftUI Target Integration Package / distribution unit / supplier | Can bundle board definitions, BSP bindings, adapters, presets and evidence. Installation confers no device rights. | Vendor, community or product maintainer versions and retires the package independently of sessions. | Selected dependencies → integrator, preset user and successor | Optional, all. Direct composition can omit it. Several presets can share a package. | [Q05][config]. Distribution format open. Distinct from a SwiftPM target, display target and physical unit. |
| A03 · Preset / configuration source / integration maintainer | Supplies defaults, sizing rules, permitted overrides and arrangements for backing. No implicit initialization rights. | Author versions defaults. Product chooses overrides before assembly. Actual resources remain with providers through retirement. | Typed supplier options, wiring and requirements → A08, A13 and optional runner | All. Required for the preset path. Explicit inputs use the same checks. Replace only documented choices. | [EI-003][ei], [Q03][assemble], [Q06][reserve]. Specific overrides and coverage open. |
| A04 · Generic Reference Integrations / reusable target compositions / GiftUI | Bound reference combinations for validation. A passing run creates no release obligation. | Maintainers prepare the route. Product instantiates it per assembly. Each Host retires separately. | Reusable framework and target bindings → clients, porters and QA | Three required I4 routes. M native app lifecycle, P framebuffer/PiScreen, N Zephyr SPI TFT. Each exercises recording replacement. | [I4-AC-001–004][i4], [Q05][support], [transition][transition]. Native wiring, Pi port and N requalification need evidence. |
| A05 · Product entry point / composition root / [X01 product role](clients.md) | Selects root UI, preset or explicit participants, permissions and platform context. Leaves reusable wiring and checks to the assembly. | Product creates its application state and dependencies, authorizes startup or delegates to a runner, retains surrounding lifecycle after stop. | A01, optional A02–03, product services → A08, A16 and session caller | Required, all. Generic virtual, board preset and custom integrations are paths through the same rules. | [Client composition][client], [Q07][setup]. Public walkthrough and separate consumer proof pending. |

## Inputs, computation and preparation

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| A06 · Typed settings / values and derivation rules / participant owners | Fix or derive a parameter. Under A3 derive by default where both modes exist. Never adjust an explicit limit to rescue a rejection. | Preset or integrator supplies choices. Owner computes values before validation. Keep origins needed by construction and reproduction. No general history requirement. | Platform constraints, optional workload bounds and owner facts → A08 | Required inputs depend on participant, all. Supplier options can change before assembly. | [Q05 minimal model][opaque]. Exact per-owner input set open. |
| A07 · Application Requirements / workload declaration / client with Frontend and component suppliers | Describe UI needs, input, permitted alternatives, assets, bounds, multiplicity and possible overlap. Exclude client dependency graph and product priorities. | Component author defines behavior and order. Client adopts it. Frontend prepares bounded data with missing guarantees supplied by client or vendor. Assembly fixes inputs before checks. Retention beyond dependent checks unspecified. | Root UI declaration and owner bounds → sizing, A17 and A22 | Required, all. Type hints optional. Changed needs require fresh checking even if A09 matches. | [Q04 declarations][declare], [RFC-002 portable UI][portable]. Representation of opaque and conditional uses open. |
| A08 · Composition / preparation mechanism / GiftUI and concrete integration | Combine typed owner results and bind each permitted variant to its own evidence. No body evaluation, capability selection, mandatory parallel graph description or budget search. | Concrete composition runs before pure validation. Inputs stay correlated through verification. No independent live coordinator specified. | A05–07 plus applicable A10–15 → A09 and checked assembly inputs | Required, all. Integrators vary selected bindings and factories, retaining common obligations. | [Sizing][sizing], [construction dependencies][edges]. Concrete dependency order and feasibility open per route. |
| A09 · HostConfiguration / immutable infrastructure description / assembled integration | Fully determined profile, components, connections, configured platform bindings, policies and limits. Excludes grants, application, workload, probe transcript, verdict and support claim. | Composition creates it before A17. Available without a live session. Assembly preserves the checked facts. Physical storage and final disposal unspecified. | A08 → A17, A26 and configuration evidence | Required, all. Recompose to change it. A fully determined policy may permit several realizations. | [Q05][config], [Opaque][opaque]. Private settings stay opaque. Relevant guarantees and effective limits remain inspectable at their contract boundary. |
| A10 · Probe or attachment / preparation operation and observation / authorized platform owner | Establish device facts that require observation outside pure validation. Pending, failed, unperformed and confirmed negative observations differ. No amendment of live snapshots. | Product or BSP authorizes access. Binding owner probes before dependent computation or check, scopes evidence to device and validity, cleans provisional effects and rejects late results. | Actual device and access → parameter owner, A17 and A26 | Conditional, all. Exclude an optional path explicitly only when shared safety still holds. Reopening may invalidate proof. | [Q04 probe cases][endpoint], [review][probe]. Validity and cleanup evidence needed per adapter. |

## Provision and claims about resources

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| A11 · Static profile, limits and storage audit / contract and evidence / GiftUI runtime and storage owners | Establish finite limits and actual capacities. Profile evidence alone cannot validate an application or endpoint. | Profile owner checks storage and produces audit before use. Current coordinator retains immutable limits and audit through its lifetime. Each owner ends borrows before backing reuse. | Configured limits, supplied storage and generated inputs where applicable → A17, runtime factory and coordinator | Required, all. One Static route per target. Backing can vary within owner guarantees. | [SPEC-013][profile], [Q06][static]. I4-06 reassesses ownership and evidence. Existing proof machinery gives no successor assurance. |
| A12 · Supplier guarantees and resource requirements / owner-specific contracts / GiftUI, supplier or product | Declare access, capacity, placement, lifetime, callback and failure requirements. Distinguish declared, verified, unknown and contradicted facts. | Each supplier checks local invariants. Integrator collects evidence before dependent work, preserves validity during use and reassesses changes. | Participant contract and observed facts → A08, A17, A26 and consumer | Required where relied upon, all. Same rule for external and first-party implementations. No shared evidence provider required. | [Q06.1][trust], [Q06.3][facts]. Actual route qualification open. Unknown private cost can block a claim without blocking safe startup. |
| A13 · Reservations and loans / concrete backing / participants, product or BSP | Supply runtime, input, rendering, staging and callback memory as needed. Count aliases once and prove exclusion or joint peak. No universal manager. | Preset arranges defaults or lender provides a region. Validate provision, bind or acquire required reserves in construction. Lender keeps ownership. Return after last use including rollback and outstanding device access. | A07, A09, A11–12 → actual participants and I4 evidence | Mandatory reserves, all. Loans conditional. Compatible provision can replace defaults within a supported binding. | [C03][reserve], [memory][memory], [Q03][resource]. Exact owners, access domains, peaks and release proofs per configuration open. |
| A14 · Device and service grants / authority / product, platform or BSP | Permit scoped bus, DMA, executor or device access. Separate arbitration, presentation authority, initialization, reset and shutdown rights. | Product or service owner grants access. Binding verifies continued rights before use, ends only session access after completion. Shared service may outlive Host. | Provider rights and arbitration → probe, factory, Input and Backend as applicable | Conditional, all. Specific owner and arbitrator vary. Shared peripherals especially relevant on N. | [C03][provision], [Q03 example][resource]. Check revocation, completion path and unrelated clients separately. |
| A15 · Exact UI asset binding / package and identity contract / product, GiftUI and resource supplier | Join exact metrics and raster realization. Equal capacity or address cannot establish matching content. Excludes asset loading and ambient discovery. | Product selects package. Resource owner validates. Target Host retains immutable package until last consumer retires, including failed startup. | Concrete resource package and shared identity vocabulary → A17, layout, runtime, render, raster and Backend | Required for current text path, all. Replace with matching validated package at assembly. | [ADR-023][identity], [SPEC-005][text], [RFC-003][asset]. Public access proposed. Existing SPI remains package-only. |

Static bounds cover GiftUI preparation through destruction, including its
generated code, bridges and callbacks. An allocation required on GiftUI's
behalf still counts. External private policies do not establish whole-image
compliance. See [Q06.2][static] and [I4-AC-007/012][i4] for the independent
integration and adoption checks.

## Selection, construction and delivery

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| A16 · Public assembly / integration operation / GiftUI | Validate, construct and verify together. Expose an inactive Host and any external interfaces only on success. Never activate or accept a saved verdict. | Product invokes once per assembly with prepared inputs. Assembly keeps checked data internal and unwinds partial acquisitions before returning failure. | A05–15 → A17, A26 and caller | Required, all. Preset and explicit routes share this operation. No alternative bootstrap. | [Q03 option A][assemble]. Minimum public access and inactive disposal details open. |
| A17 · Assembly Validation / pure mechanism / GiftUI assembly | Check cross-owner compatibility in order. Preserve first failing stage and cause. No callbacks, live construction, driver access or repeated per-frame check. | Assembly invokes over immutable inputs. Validation returns failure or internal report to same operation. Retained data follows owner requirements. | A07, A09–15, A19, A24 → calls A20 and uses A22, supplies A25 | Required, all. Common rules, no public validator replacement selected. | [C02][validate], [SPEC-015][s15]. Remaining check order and revised owner mappings need review. |
| A18 · GiftUICapabilities / foundational module / GiftUI | Own typed vocabulary, resolution and evaluation rules. Excludes product behavior, device handles, concrete implementation imports and live health. | Framework maintains code and catalogue. Callers supply bounded values and workspace. No live service or registry lifetime. | Independent foundation → owner adapters and assembly | Required, all. Implement an existing role. Catalogue changes need GiftUI review. | [ADR-019][resolver], [RFC-006][caps]. Only raster family in current contract. Cross-family model exploratory. |
| A19 · Typed requirements, contributions and policy / values and local adapters / participant owners and product | Express actual operations, realizations, formats, lifetimes, limits and allowed preferences. No contributor certifies the complete path. | Owners translate local facts before resolution. Assembly gathers bounded inputs. Original devices stay with owners. Input storage lifetime beyond checks unspecified. | Render producer, raster Backend, surface/display and host resource policy → A17 and A20 | All four roles required, all. Supplier can fill a known role. Retain rectangles, positioned text, straight-line strokes, clipping and damage even for smaller UI. | [SPEC-004 roles][roles], [catalogue][catalogue], [RFC-006][caps]. Review constraints that cannot yet be expressed before selection. |
| A20 · Capability Resolution / pure operation / GiftUICapabilities | Resolve one stack path under mandatory constraints before preferences. No retries, registration-order preference or claim based on controller alone. | A17 alone calls once if stage reached, zero on earlier failure. Assembly supplies bounded workspace and consumes value or typed absence. | A19 and validated limits → A21, compatibility checks or A29 | Required stage, all. Fixed semantics. Product policy selects only within conforming options. | [C04][impact], [mixed failures][mixed]. SPEC-004 precedence needs owner reconciliation. |
| A21 · Effective snapshot / immutable result / configured stack | Record end-to-end behavior and bounds. Separate support from policy, operational health and current admission. | Resolution creates it. Target assembly retains successful result through last authorized consumer. Discard failed assembly results without publication. | A20 → A22, endpoint checks and approved read-only consumers | Required on success, all. Material change requires fresh assembly. No live mutation or general public access. | [ADR-017][planes], [SPEC-004 lifetime][snapshot], [Q04][outcome]. Target physical storage open. |
| A22 · Requirement Evaluation / pure operation / GiftUICapabilities | Select first jointly admissible alternative in declared order for each use. Require matching evidence for the same variant across all supported states. No automatic search or UI priority inference. | Assembly supplies bounded facts against frozen result. Evaluation completes before construction. No live owner or callbacks. | A07, A21 and per-variant eligibility from assembly → A23 or A29 | Required coverage, all. Components supply permitted alternatives, clients never select graphics at runtime. | [RFC-006 Q04][evaluate], [shared constraints][declare]. Exact order against other rejection stages and bounds for combinations open. |
| A23 · Fixed per-use choices / checked data / assembly and consuming components | Bind selected implementation to use, workload and resources. No re-selection on navigation, branch change or frame execution. | Stack fixes choices before startup for assembled Host lifetime. Owners preserve applicable choices through use. Physical holder unspecified. | A22 → verified bindings, Frontend and realization where needed | All declared uses, all. Different uses can differ. Changing choices requires reassembly. | [C04][impact], [Q04][declare]. Correlation of use identity before and after UI derivation needs evidence. |
| A24 · Endpoint constraints and projection / inert evidence / factory and validation | Check exact selected configuration independently, including region, workspace and work limits beyond snapshot. No second caller expectation. | Factory supplies constraints before validation. Validator checks one matching projection against selection and preserves it through construction audit. | Factory facts and A21 → A25 and A26 | Required raster path, all. Adapter replacement demands fresh projection and audit. | [Endpoint review][endpoint]. Confirm independently supplied constraints and actual shared health identity. |
| A25 · Checked handoff / internal data / assembly | Carry same inputs, report, selection and projection to construction. Report equality cannot renew a grant or redirect a device. | A17 releases checked data only after success. A16 maintains continuity through A26. Final retention of individual fields beyond audit open. | A17, A21, A23–24 → A26 | Required, all. No caller-supplied equivalent or reusable token. | [Q03][assemble], [Q04 substitution case][audit]. Concrete Static representation open. |
| A26 · Factory and verification / construction mechanism / concrete assembly | Construct or bind owners in dependency order. Check actual owners, resources, endpoint and both access routes. No second resolution. | Assembly invokes after valid report. Factory and owners retire mismatched instances after last access. Successful bindings pass to configured assembly. | A25 plus actual grants and resources → A27 and optional A28 | Required, all. Factories depend on selected participants. No universal construction graph in target. | [Q03][edges], [ADR-038][graph]. Concrete dependencies, exclusivity and retirement proof outstanding. |
| A27 · Session bindings / verified connections / assembly | Supply Host Core the participant operations and effects it coordinates. No general ownership transfer or access to client internals. | Factory binds selected owners. Assembly establishes lifetime. Host Core coordinates shutdown with each owner through last session access. | Frontend, Backend, Platform Execution, applicable Input and backing → Host Core | Required, all. Direct conformance possible. No common wrapper or public Frontend replacement implied. | [Q03 option C][access], [common coordination][common]. Exact owner interfaces and access evidence open. |
| A28 · External participant access / optional instances / concrete integration | Allow selected loop operations such as polling Touch or delivering completion. No UI admission, activation, teardown or mutable device directory. | Assembly arranges instances and lifetime against same verified participants. Retain needed completion paths until retirement and reject old callbacks. | A26, shared participants and grants → firmware, native loop or runner. Core sees only session effects. | Conditional, all. Can be hidden by runner or absent with autonomous devices. | [Q03 option C][access], [Static checks][external]. Verify conflicting access is excluded across both routes. |
| A29 · Setup outcome / observable result / integration and stage owners | Convey success, permitted substitution or first blocking failure independent of diagnostics. Identify affected need, limiting participant and reason in context. Name the selected alternative when substituted. No partial activation, client graphics query or proof of authorization. | Owner produces result at applicable build, preparation, assembly or startup boundary. Caller receives outcome. Persistence and notice transport unspecified. | Checked facts, selected uses and attributable causes → application integration and evidence | Required as applicable, all. Fixed meaning. No general inspection surface or replacement policy selected. | [30 December amendment][outcome], [FW-069][inspect]. Notice delivery deferred until a supported component needs it. |

## Evidence and stewardship outside the session

| ID · name / kind / affiliation | Role and limit | State, owner and lifetime (create/configure → finish) | Depends on → serves | Need, targets and replaceability | Basis and open point |
| --- | --- | --- | --- | --- | --- |
| A30 · Reproducible target profile / evidence record / integration | Identify actual hardware revision, wiring, components, overrides, linked archives, build inputs, policies, capabilities and limits. Separate workload, probe context, observations and claims. No configuration ID or live grant. | Integrator records actual build and results. Configuration owner retains with evidence across upgrades. Storage format and retention period unspecified. | A06, A09–15, A21, A29 and observed builds → QA, tools and A31–32 | Required for reproducibility, all. Revise on material change. No device-side history implied. | [Proposal evidence][proof], [Q05][support]. Tool comparison still unverified. |
| A31 · Configuration owner / responsibility / integration maintainer | Review claims, accept reports, investigate cross-component regressions and determine which evidence still applies. Never waive fresh assembly validation. | Maintainer takes responsibility for named coverage and supporting records. Recheck uncertain dependencies or leave claims open. Handoff or end of support outside Host. | A30, qualification results and limitations → users and A32 | All. Evidence review needed for reuse, support obligations conditional on claim. Owner can change. | [C14][support], [Q05][claims]. No assigned person or published coverage inferred. |
| A32 · Release owner / authority / publisher | Authorize scoped publication and communicate changes, limitations and end of support. No automatic commitment by component vendors. | Publisher holds version and release authority until withdrawal or transfer. Can coincide with A31. | Configuration evidence and actual authority → adopters and successor maintainer | Conditional on release or EI-008 rehearsal, all. Succession can use local package source. | [EI-008][ei], [C14][support]. Named assignments and release choices remain open. |

## Reading the boundaries

- **Current authority.** [ADR-038][graph] and [SPEC-015][s15] retain the
  eighteen construction records and graph-first rejection. Removing that
  representation from the draft leaves [module direction][dag], concrete
  dependency checks and the four [raster roles][roles] intact. The approved
  [resolver behavior][behavior] and [error priority][error] disagree on
  producer versus workspace order and mixed capacity versus policy failure.
  [Q04][mixed] favors the ranked errors pending owner review.
- **Historical implementation evidence.** The [isolated checks][audit] found
  that an independently changed expectation could hide a tile-visit limit
  change from 80 to 79. The [call-count study][twice] found an extra resolution
  in two assembly paths. These observations motivate A20 and A24–26. They
  do not measure production startup or establish a fix.
- **Open lifetime case.** The product may [decline startup][decline]. Owner
  cleanup still applies. Trace who triggers that cleanup after a successful
  assembly already holding a loan or registration, how external access ends
  and what establishes last use without an active service turn. No separate
  disposal operation is assumed.
- **Deferred work.** [FW-007][search] and [FW-051][live] cover automatic search
  and live reselection. [Q05][q05] separates generic settings access and
  reusable inputs from required owner facts. [Q06][q06] separates public
  storage overrides, allocation policy and external enforcement from actual
  resource guarantees. [FW-069][inspect] preserves the [EI-006 evidence][proof]
  obligation. Silent success for content C on two adapters cannot prove their
  effective limits match. The [scroll comparison][abc] is a reasoning fixture.

[ei]: ../../../proposals/proposal-007-external-application-integration.md#success-criteria
[proof]: ../../../proposals/proposal-007-external-application-integration.md#evidence-for-each-host-obligation
[i4]: ../../../iterations/iteration-004-backend-and-application-integration.md#success-criteria-and-validation
[dag]: ../../../adrs/adr-008-module-dependency-graph-and-package-topology.md#decision
[resolver]: ../../../adrs/adr-019-bounded-host-capability-resolution.md#decision
[planes]: ../../../adrs/adr-017-capability-and-operational-state-planes.md#decision
[graph]: ../../../adrs/adr-038-construction-graph-and-operational-contracts.md#decision
[identity]: ../../../adrs/adr-023-exact-font-resource-identity.md#decision
[s15]: ../../../specs/spec-015-host-configuration.md#construction-and-validation
[profile]: ../../../specs/spec-013-runtime-profiles.md#construction-and-validation
[text]: ../../../specs/spec-005-text-resources.md#module-contract
[roles]: ../../../specs/spec-004-capability-contribution-and-resolution.md#role-addressed-contribution-buffer
[catalogue]: ../../../specs/spec-004-capability-contribution-and-resolution.md#requirement-and-contribution-declarations
[snapshot]: ../../../specs/spec-004-capability-contribution-and-resolution.md#state--lifecycle
[behavior]: ../../../specs/spec-004-capability-contribution-and-resolution.md#behavior
[error]: ../../../specs/spec-004-capability-contribution-and-resolution.md#error-handling
[asset]: ../../../rfcs/rfc-003-deterministic-text-rendering-architecture.md#external-exact-resource-binding
[public]: ../../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#public-assembly-and-integration-boundary
[portable]: ../../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#portable-ui-declarations
[caps]: ../../../rfcs/rfc-006-capability-system-architecture.md#resolution-and-evaluation-amendment--2026-12-23
[evaluate]: ../../../rfcs/rfc-006-capability-system-architecture.md#q04-composing-requirements
[mixed]: ../../../rfcs/rfc-006-capability-system-architecture.md#q04-mixed-failure-precedence
[inspect]: ../../../future-work/fw-069-capability-inspection.md
[search]: ../../../future-work/fw-007-cost-aware-capability-planning.md#competing-uses-at-assembly
[live]: ../../../future-work/fw-051-component-reselection.md
[resource]: ../q03/resource-provision.md
[twice]: ../q03/capability-system.md#проверка-числа-вызовов
[probe]: ../q04/README.md#когда-проба-влияет-на-сборку
[audit]: ../q04/README.md#передача-конфигурации-фабрике
[abc]: ../q04/README.md#проверка-наборов-требований
[q05]: ../q05/README.md
[claims]: ../q05/README.md#минимум-обязательств
[q06]: ../q06/README.md
[transition]: ../q06/static-runtime.md
[config]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#configuration-and-support-model
[reserve]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#mandatory-reservations-before-activation
[support]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#support-claims-and-responsibilities
[client]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#client-composition-and-declarative-ui
[setup]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#client-setup-and-adapter-replacement
[opaque]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#composition-inputs-and-effective-configuration
[declare]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#ui-requirements-and-conditional-use
[sizing]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#resource-sizing-and-configuration-validation
[edges]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#construction-dependencies
[endpoint]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#independent-endpoint-validation
[static]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#static-allocation-boundary
[trust]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#supplier-trust-boundary
[facts]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#required-facts-for-startup-and-resource-use
[memory]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#memory--binary-size
[provision]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#resource-provision-and-ownership
[assemble]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#public-assembly-operation
[validate]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#assembly-validation
[impact]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#capabilities-impact
[access]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#participant-access-after-assembly
[common]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#common-coordination-and-raster-specific-composition
[external]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#inter-frame-progress-checks
[outcome]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#declared-needs-and-setup-outcomes
[decline]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#stop-intent-during-startup
