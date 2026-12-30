# GiftUI Host target architecture inventory

**Stage 1 complete for discussion · RFC-013 not ready for approval.**

30 December 2026 · `iteration-004-host` · `67a94de64e9906bbdd1630df52a42e4ae5c43f7c`

The product chooses the stack, supplies its application and decides when UI work may run. A single public assembly path checks and binds the selected participants. Host Core coordinates **one session**. Frontend owns UI meaning, Backend owns output and Input supplies observations. The critical handoffs are who can use a resource, who can commit a frame and who can attest that a particular revision was shown.

[Catalogue](#catalogue) · [Maps](maps.md) · [Contract backlog](boundaries.md) · [Five review questions](decisions.md) · [Conflicts and consolidation](reconciliation.md) · [Traceability](traceability.yaml)

## How the parts fit

```mermaid
flowchart TD
    Product["Product and application"] -->|"root, needs, settings and grants"| Assembly["Composition, validation and construction"]
    Platform["Platform and suppliers"] -->|"facts and bindings"| Assembly
    Assembly -->|"verified session"| Core["Host Core"]
    Assembly -->|"optional device access"| Loop["Product loop or runner"]
    Loop -->|"start and service"| Core
    Core -->|"work via platform binding"| Loop
    Core -->|"admit a turn"| Front["Frontend and UI Runtime"]
    Input["Input and target gate"] -->|"checked observations"| Front
    Front -->|"direct frame offer"| Back["Backend and presentation"]
    Back -->|"readiness, faults and last use"| Core
```

This overview combines interactions. The [separate maps](maps.md) distinguish module dependencies, construction inputs, calls, facts and ownership. An arrow does not imply a public interface. Core also coordinates participant startup and retirement. The external loop can drive devices without going through Core for each poll.

1. **Before activation** the client declares needs through components and supplies missing bounds. Composition combines typed inputs into one fully determined HostConfiguration. Opaque applies to private settings. Required facts remain available for validation. A description, a grant, a capability result and a reproducible profile are different things.
2. **During setup** the stack resolves once if validation reaches that stage. Every declared use needs a jointly valid choice, including hidden branches. Reject unmet needs before activation. Preserve the observable outcome of a permitted substitution. No live UI query, screen gate or automatic search follows. The factory checks both session and external bindings against the same inputs.
3. **During service** synchronous startup leaves the first UI work pending. The scheduler grants a turn. Core checks control and eligibility. Execution in Frontend seals and finalizes. Backend receives the offer directly. Semantic publication, irreversible transfer, logical frame and routing commit, buffer release and observed presentation are distinct facts.
4. **At stop or failure** owners protect the affected operations. Core closes ordinary admission on loss of operability and coordinates retirement through service. The product acts after safe return. It can keep its own sources and services running. No returned loan may still be in use.

## Catalogue

The four files contain **106 indexed entries**. Some entries describe different views of the same participant. For example X01 and A05 denote the same product entry, A15 and F10 cover selection and use of the same asset, and E16 belongs to F04. The count is for navigation only.

| IDs | What to look up |
| --- | --- |
| [X01–13](clients.md#application-and-product) | Product, client, application bindings, model, services, platform authority and evidence consumers |
| [A01–10](composition.md#choosing-an-integration) | Target Package, presets, reference paths, [configuration, requirements and preparation](composition.md#inputs-computation-and-preparation) |
| [A11–15](composition.md#provision-and-claims-about-resources) | Static limits, supplier guarantees, reservations, access rights and exact assets |
| [A16–29](composition.md#selection-construction-and-delivery) | Validation, capability system, checked handoff, factory, bindings and outcomes |
| [E01–12](execution.md#session-authority) | Host, Core, activation, service, [execution environment and scheduler](execution.md#platform-and-scheduling) |
| [E13–24](execution.md#work-execution-and-transfer) | Wake, execution, handoff, [failure, diagnostics and retirement](execution.md#failure-product-response-and-shutdown) |
| [F01–15](participants.md#frontend-and-portable-contracts) | Declarative UI, UI Runtime, semantics, observation, layout, drawing, production and actions |
| [B01–12](participants.md#backend-and-physical-output) | Endpoint, raster, display, bridge, transport, progress and presentation rights |
| [I01–04](participants.md#input-and-target-evidence) | Source, calibration, observation-time eligibility and bounded pointer sequence |
| [V01–06](clients.md#test-and-evidence-path) | Test Host, runner, substitutes, recording display, modeled eligibility and comparisons |
| [A30–32](composition.md#evidence-and-stewardship-outside-the-session) | Target profile, configuration owner and release owner |

Each entry identifies kind and affiliation, purpose and exclusions, state and lifetime, creator or provider, consumers, dependency direction, required cases, substitution and evidence. The group introductions supply shared lifecycle rules. “All” means applicable on M/P/N under the row's stated conditions. Unspecified concrete creators, holders, storage or delivery mechanisms remain open. No row implies a Swift type, package, thread or allocation.

## Three Static targets

| Key and reference integration | Environment and distinguishing concerns | Evidence still needed |
| --- | --- | --- |
| M · macOS Native Application Host | Native lifecycle and window, authorized scheduling, pointer input and display | Native execution and recording adapter, startup failures and shutdown. A harness alone cannot establish window behavior. |
| P · Raspberry Pi 1 Linux Display Host | ARMv6 `armv6-unknown-linux-gnueabihf`, framebuffer and PiScreen. Input calibration independent of control positions. | Static port, real dependencies and backing, recording compile/link, connected display, timing and input checks. |
| N · Zephyr Generic Embedded Host | `nrf52840dk/nrf52840`, SPI TFT, shared bus and touch, firmware scheduling and constrained memory | Actual Embedded Static image and VFP ABI, main/IRQ cost, callback and transfer lifetimes, recording compile/link and connected evidence. |

[Scope and success criteria][i4] · [target transition](../q06/static-runtime.md) · [reference integrations](../q05/README.md#generic-reference-integrations). Check the public consumer, preset setup and independent adapter, then the actual Analyzer migration. I4-AC-012 retains the Analyzer-specific sustained run of at least 30 seconds at 80 events/s with a four-FPS target. Neither this rate nor its queue sizing governs reusable GiftUI. The Test Host supplies software observations only.

## Review focus

| Topic | What remains to establish |
| --- | --- |
| [D01](decisions.md#d01) | Independent Backend use. Logical independence and a direct offer are clear. A separate public construction path is unestablished. |
| [D02](decisions.md#d02) | The release point for a verified assembly that never starts. |
| [D03](decisions.md#d03) | Valid mutation and reporting before the first live UI observation. |
| [D04](decisions.md#d04) | Progress for new UI demand behind an outstanding presentation wake. |
| [D05](decisions.md#d05) | A bounded action target for a local-state-only UI. |

Two current text conflicts stand out in [G01–02](reconciliation.md#current-authority). The draft distinguishes incomplete production after transfer from false acceptance and follows ranked resolver failures. Owner approval is still required. [G03–11](reconciliation.md#where-the-target-differs-from-existing-ownership) separate migration and evidence needs from those conflicts. The [recommended order](boundaries.md#suggested-order-after-discussion) starts with access and last use. Contract design awaits discussion of this inventory.

## Provenance and limits

- **Authority.** Post-MVP, [ITERATION-004 r16][i4] approved, [PROPOSAL-007](../../../proposals/proposal-007-external-application-integration.md) accepted including the [30 December amendment](../../../iterations/iteration-003-review/proposal-007-acceptance.md#effective-capabilities-amendment). The [feature](../../../features.yaml) is at `decision` across multiple RFCs. [RFC-013][r] itself remains `draft`. Current accepted ADRs and approved owner contracts, including implementing and implemented Specs, continue to govern. The [closed MVP](../../../iterations/iteration-001-mvp.md) explains the inherited matrix.
- **Draft.** The current [question register][q], [dated decisions](../README.md) and [companion amendments](../answers-and-companion-amendments.md) guide reconstruction. RFC-002/003/005/006 are reopened drafts. The four [candidate ADR clusters][adr] remain composition, execution and retirement, capabilities, and Static integration. No extraction or approval here.
- **Navigation.** Join [CP1 requirements](../checkpoint-1/requirements.md), [CP2 mechanisms](../checkpoint-2/mechanisms.md), [CP3 cards](../checkpoint-3/contracts.md), [CP4 cases](../checkpoint-4/stress-tests.md), [CP5 coverage](../checkpoint-5/traceability.yaml) and [CP6 findings](../checkpoint-6/traceability.yaml) by ID. The [local index](traceability.yaml) maps C01–14 to entries and public audiences. REQ-02/28/31/32 have external checks. T22–24 remain future scenarios. Earlier wording is qualified in the [consolidation queue](reconciliation.md#consolidation-queue).
- **Limits.** This is document and source review. No new builds, measurements, hardware runs, system audit or proof of deployability. No scope or lifecycle status changed. The [engineering gates](../../../engineering/FEATURE_LIFECYCLE.md) remain in force.

## Documentation checks

- Local link and heading checks, table shape and index coverage passed. All 106 catalogue entries occur in the local index. All 32 CP5 requirements have either a covered contract or an external check. All 14 CP6 findings have a reference in the backlog. Coverage means that a review location exists.
- `ruby scripts/governance/build-authority-graph.rb --check` passed with 248 nodes and 2,278 edges after adding the two missing reciprocal metadata links from FW-055 and FW-056 to FW-069. Their deferred scope and status are unchanged.
- `ruby scripts/validate-governance.rb` still reports the same 31 errors as the clean baseline. Accepted ADRs reference the four reopened draft RFCs. Preserve those statuses pending human review. See the [companion history](../answers-and-companion-amendments.md).

[i4]: ../../../iterations/iteration-004-backend-and-application-integration.md#success-criteria-and-validation
[r]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md
[q]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#open-questions
[adr]: ../../../rfcs/rfc-013-external-application-and-backend-integration.md#decision-summary
