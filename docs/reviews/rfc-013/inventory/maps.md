# Dependency, ownership and lifetime maps

[Inventory](README.md) · Stage 1 · 30 December 2026 · draft target at `67a94de6`

Each diagram uses a single meaning of direction. See [entity IDs](README.md#catalogue) and [boundary index](boundaries.md). An association does not imply a stored reference. A value passed during an operation does not in itself introduce a construction dependency.

## Logical hierarchy

| Responsibility | Parts in this view | Boundary |
| --- | --- | --- |
| Product | Application, product entry, external executor, runner or loop, services, devices, optional other clients | Owns business behavior, scheduling policy and authority to lend resources. |
| Integration | Public products, optional Target Package and preset, explicit settings, preparation, validation, construction and verification | Establishes compatible participants and any extra external operations. Only the selected assembly determines actual instance count and storage. |
| Configured Host | One session, Core coordination of startup, service and retirement, verified participant bindings | Supplies the product's UI integration boundary. No universal parent object or access to every implementation detail implied. |
| Frontend | Declarative UI, requirement preparation and UI Runtime. Runtime coordinates Execution, semantics, observation, interaction, layout, drawing and production | Owns UI meaning and publication. Execution controls the admitted cycle. The product owns application state it supplies. |
| Backend | Endpoint, raster realization, surface and buffering, presentation adapter, injected transport and hardware access where applicable | Owns realization, commitment to output, operational health and lower-layer progress. Some devices remain product-owned. |
| Input | Observation source, normalization and connection-specific sequence information | Uses target-local eligibility. Interaction and dispatch remain in Frontend. |
| Platform integration | Execution binding, progress paths, scheduler connection, surface authority, concrete clocks, BSP, arbitration and driver bridges as needed | Execution binding is mandatory independently of input devices. No required common service container. |
| Cross-cutting responsibilities | Capability vocabulary and decisions, exact resources, reservations, bounded outcomes and diagnostics | Each has designated owners. No central resource manager, global error handler or per-frame resolver. |
| Verification and distribution | Test composition, recording adapter, controlled target, profiles, checks, release and succession | Uses real boundaries with substituted providers. Verification evidence stays outside session authority. |

Read against [module responsibilities][modules], [Q03](../q03/conclusion.md), [target support][claims] and [proposal roles][p]. The hierarchy groups related work, without nesting Frontend, Backend or Input under Core as their implementation owner.

## Types and modules

Arrow means **requires a contract at build time**. Boxes name consumer surfaces, except the existing modules marked by their actual names. This is a partial order of dependencies, not a proposed SwiftPM manifest.

```mermaid
flowchart TD
    View["Portable UI source"] --> UI["GiftUI"]
    Entry["Product entry or selected preset"] --> API["Public assembly contracts"]
    Entry --> Supply["Chosen platform and supplier bindings"]
    Supply --> Ports["Narrow integration contracts"]
    API --> Ports
    Owner["Assembly validation and translation"] --> Caps["GiftUICapabilities"]
    Owner --> Facts["Inert participant facts"]
    Bridge["Concrete frame binding"] --> Offer["One-shot endpoint contract"]
    Adapter["Raster adapter"] --> Offer
    Adapter --> Lower["Display and transport contracts"]
```

- [ADR-007](../../../adrs/adr-007-integration-ownership-and-host-composition.md) and [ADR-008](../../../adrs/adr-008-module-dependency-graph-and-package-topology.md) retain lower contract dependencies and acyclic imports. The absence of a common construction graph in the draft does not relax these constraints.
- [RFC-002](../../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#portable-ui-declarations) places translation on the integration side. Neither portable declarations nor the resolver require a mutual import. Neither Host Core nor the reusable participants import a client's repositories. A runtime callback to a product does not imply importing that product.
- Exact public transitive types, generated code dependencies and visibility are unresolved. [SPEC-002](../../../specs/spec-002-portable-foundation.md#public-contract) still restricts normalized pointer values. Compare [current source](../../../../Package.swift) with the explicitly historical [module snapshot](../../../architecture/module-dependencies-and-interfaces.md). Logical separation supplies no new product or ABI guarantee.

## Preparation and assembly

Arrows carry **input or result**, not calls, imports or lifetime. Dependencies may be satisfied statically. A necessary device fact precedes whichever computation or check needs it. The drawing omits failure exits and does not order all validator subchecks.

```mermaid
flowchart TD
    Root["Root, components and supplier bounds"] --> Needs["A07 Application Requirements"]
    Settings["Preset or explicit inputs"] --> Compose["A08 Composition"]
    Needs --> Compose
    Providers["Platform facts and available provision"] --> Compose
    Compose --> Config["A09 HostConfiguration"]
    Compose --> Uses["Bound alternatives and evidence"]
    Config --> Check["A17 Assembly Validation"]
    Uses --> Check
    Providers --> Check
    Check --> Result["A25 Checked inputs, projection and choices"]
    Result --> Make["A26 Factory and verification"]
    Live["Actual grants, owners and backing"] --> Make
    Make --> Inactive["Inactive Host and session bindings"]
    Make --> External["Optional external operations"]
```

**One public assembly operation** encloses validation through verification. Failure exposes neither route. Inside validation, mandatory evidence and earlier checks gate one stack resolution. Requirement Evaluation consumes that result and matching workload evidence. Factory constraints come from an independent source. The projection is checked again against the actual endpoint without rerunning the resolver. A07 can affect sizing without becoming part of A09. A profile retained with evidence does not authorize creation. See [C01–04][validation], [projection][projection] and [order][order].

## Runtime calls

Arrows mean **invocation or delivery**, including conditional and deferred paths. They do not form one synchronous call chain. Platform delivery separates the wake from a later grant. Host coordination and direct producer-to-endpoint transfer use different boundaries.

```mermaid
flowchart TD
    Product["Product or runner"] -->|"start or request stop"| Host["Host Core"]
    Host -->|"work reason"| Binding["Platform Execution Binding"]
    Binding -->|"arrange later service"| Loop["Product loop and scheduler"]
    Loop -->|"serialized service"| Host
    Host -->|"at most one eligible step"| Runtime["Frontend Execution"]
    Runtime -->|"offer once"| End["Backend endpoint"]
    End -->|"invoke if admitted"| Produce["Frontend producer"]
    Produce -->|"ordered operations"| Sink["Backend sink"]
    Runtime -->|"dispatch eligible action"| Client["Client handler"]
```

The scheduler decides when a UI turn is permitted. Core checks live session and control. Execution acknowledges Runtime work, seals and finalizes. The endpoint can decline before calling the producer. The producer's synchronous calls into a sink do not transfer the producer itself. A poll or completion may happen with no UI opportunity. [Scheduling][schedule] · [handoff][offer] · [external operations][access].

## Runtime facts and data flow

Arrows mean **information carried**, independently of the caller. The surface owner and the connection must be known to interpret a revision. The test target can supply only its own modeled evidence.

```mermaid
flowchart TD
    Data["Client update"] -->|"bounded fact"| Admission["Execution admission and seal"]
    Source["Input source"] -->|"normalized observation"| Gate["Target-local gate"]
    Physical["Eligible presentation at observation"] --> Gate
    Gate -->|"event with provenance"| Admission
    Admission -->|"checked pointer phases"| Interaction["Interaction with committed routing"]
    Interaction -->|"eligible action"| Mutation["Runtime mutation and dispatch"]
    Admission -->|"state and completion facts"| Mutation
    Mutation -->|"frozen state"| Derive["Frontend derivation"]
    Derive -->|"published semantics and staged frame work"| Frame["Frame production"]
    Frame -->|"borrowed operations"| Backend["Backend"]
    Backend -->|"offer result and transfer evidence"| Final["Execution finalization"]
    Final -->|"committed routing on acceptance"| Interaction
    Backend -->|"readiness, faults, last use"| Session["Session coordination"]
```

The two inputs to mutation do not imply arbitrary order. Validate the pointer prefix at seal. Apply state changes, then completion facts, then revalidated actions. Post-seal arrivals wait. Device completion that only frees storage need not be a UI fact. Backpressure can leave the production body uncalled. A committed routing revision alone confers no physical eligibility. [C06–09][schedule] · [input][input] · [test evidence][test].

## Identities carried across boundaries

These are contract values within existing entries. Their presence does not imply a public token or particular storage representation.

| Identity or fact | Established by | Used for and retired by | Insufficient substitute |
| --- | --- | --- | --- |
| Live binding and grant (A10, A14, A27–28) | Platform owner and factory for the concrete connection | Owners check validity through use and isolate old routes on teardown or reconnect | Configuration equality, a reused address or a version label |
| Structural location (F06–07) | Actual bounded traversal and declaration identity | Runtime reconciles state across publications and retires a removed location on publication | A transient declaration, index or inferred body type |
| Model registration and action generation (F07, F14–15) | Observation owner creates the target generation. Runtime joins it to the action and commits the bound record with routing. | Revalidate before dispatch. A changed binding invalidates the old capture's authority. | Equal coordinates or a model reference kept by the pointer source |
| Cycle, semantic revision and frame candidate (E16–17) | Execution distinguishes a sealed turn, a complete publication and a particular offer attempt | Correlate outcomes, current state and pending presentation. Abort does not undo publication. | A frame candidate is not an input revision. A cycle need not produce a frame. |
| Presentation revision and observed eligibility (E17, I03–04) | Execution reserves a fresh revision. Acceptance commits it. The target attests eligibility separately. | Gate checks the observation. Execution verifies at submission and seal. Abort retires the reservation. | Recorded bytes, returned buffer, latest revision at dequeue or a reused number on another connection |
| Last access (B07, B11, E24) | Consumer or completion owner under its selected transport contract | Provider reclaims each loan only when all required accesses have ended | Stop request, acceptance, elapsed timeout or a cancellation request |

Sources include [ADR-035](../../../adrs/adr-035-runtime-derived-records-and-exact-identity.md), [ADR-033](../../../adrs/adr-033-bounded-application-actions-and-model-target-dispatch.md#decision), [SPEC-009](../../../specs/spec-009-execution-cycle-and-frame-handoff.md#frame-provenance-and-disposition), [C02][projection] and [C11][stop]. A target's proof of display eligibility and the concrete mechanism for excluding old bindings remain open.

## Instance ownership and last access

“Owns” below identifies authority and the duty to preserve lifetime. Concrete storage location, reference representation and executor assignment are open per assembly. Scope may end on refusal, failure or abandonment before activation.

| State or access | Owner and start | Permitted holders or borrowers | Earliest safe end or transition |
| --- | --- | --- | --- |
| Application graph, history, subscriptions | X02, X04–07 before or during UI lifetime | Client adapters, authorized action and read paths | Client chooses end. Detach UI delivery before backing expires even if the source continues. |
| Device facts, provisional effects | A10 platform owner before a dependent check | Pure validation sees bounded facts only | Owner drains effects on failure or transfers only authorized access. Invalidated evidence cannot follow a reopened device. |
| Configuration, checks and selected uses | A08–09, A17, A21–25 during setup | Factory consumes checked inputs. Relevant bindings retain effective facts for use. | No independent construction ticket. A changed use, binding or configuration needs fresh checks. Retire session access before reuse. |
| Reserves and loans | A11–14 owners arrange mandatory backing before activation | Selected consumers including bridges, IRQs and callbacks | After every direct and indirect last use. Count alias once. Prove non-overlap before overlay. No early return on timeout. |
| Same participant on two routes | A26–28 concrete assembly binds one checked participant or authorized views | Core's operations and optional loop-specific operations | Conflicting mutable access excluded throughout. Retire old registrations and in-flight calls before reconnection. Exact Static proof open. |
| Inactive assembly | Factory hands off verified, unstarted participants | Product controls start. Preparation and construction owners still owe cleanup. | Failed construction unwinds. Successful assembly abandoned before start needs explicit coverage, [D02](decisions.md#d02). |
| Activation effects and session phase | E02, E04–05 track even effects of a failing call | Authorized caller and participant owners | Synchronous start failure returns after cleanup with original cause. Success leaves initial work pending. |
| Wake, facts and shutdown | E13, E15–16 own Runtime reasons and admitted facts. E02, E23 own phase and shutdown. | E09 and scheduler carry notifications, without taking Runtime ownership | Only valid Runtime entry takes its wake. Post-seal work survives. Control stays actionable through retirement. |
| UI locations, observation and candidates | Frontend stages F06–08 during derivation | Scoped model reads, Layout, drawing, render producer | Publish complete semantic revision or discard staged bindings. Applied mutation survives discard. Release replaced state under its identity rules. |
| Exact package | Product selects A15. Host keeps F10 backing valid. | Layout, text, producer and raster owners | Last consumer, including failure cleanup. Same-sized bytes do not establish identity. |
| Operations and producer | Frontend E17, F12–13 for one offer | Endpoint and sink within synchronous borrow | No escape. Finish once. Pending intent E18 contains no retained producer or payload. |
| Frame and interaction routing | Execution and F14 stage corresponding state | Runtime commit and Interaction | Atomic logical commit on acceptance. Abort before acceptance preserves prior routing. Physical eligibility remains a separate check. |
| Encoded bytes, transfers and callbacks | Backend or driver under chosen B05–11 path | Legal borrowers or lower owners only | Borrow ends at call return where required. Independent bytes may survive under qualified ownership. Last read or confirmed cancellation controls reuse. |
| Presentation rights and input | Product grants surface authority. Target witnesses I03. Source owns sequence evidence. | Gate, Execution, Interaction and target-specific display path | Stale or ambiguous phases cancel. Hand over surface only when prior writes cannot affect the new owner, even after buffer release. |
| Retirement | E23–24 close ordinary admission and coordinate one ordered teardown | Keep only paths needed for mandatory finalization and completion | No access to retired Host, contexts or returned loans on completion. Independent platform work can survive under isolated ownership. New session requires fresh identities. |
| Records and claims | V02, V06 and A30–32 outside Host | Consumers, QA, successor | Owner-defined retention. Reassess after change. Evidence cannot reactivate a session. |

Basis by lifetime domain: [client][client], [provision][reserve], [startup][start], [retirement][stop], [initial model][initial], [frame][offer], [payload][payload], [input and assets][input], [support][claims]. See [decisions](decisions.md) for missing transitions and [reconciliation](reconciliation.md) for current authority.

[modules]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#module-responsibilities
[claims]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#support-claims-and-responsibilities
[p]: ../../../proposals/proposal-007-external-application-integration.md#scope
[validation]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#assembly-validation
[projection]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#independent-endpoint-validation
[order]: ../../../rfcs/rfc-006-capability-system-architecture.md#q04-composing-requirements
[schedule]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#scheduler-notification
[offer]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#direct-frame-offer
[access]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#participant-access-after-assembly
[input]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#replaceable-input-and-application-resource-bindings
[test]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#deterministic-replay-across-bindings
[client]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#client-composition-and-declarative-ui
[reserve]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#mandatory-reservations-before-activation
[start]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#startup-authority-and-service
[stop]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#drive-and-retire-a-session
[initial]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#initial-state-and-observation
[payload]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#borrowed-streams-are-not-retained-transfer-payloads
