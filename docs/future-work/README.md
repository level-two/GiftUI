# Future Work

Future Work is the cheapest durable capture for ideas, optimization
opportunities, unanswered questions, and intentionally postponed decisions.
It is not a backlog commitment or architectural authority.

- Semantics and statuses: [Documentation Rules](../engineering/DOCUMENTATION_RULES.md)
- Capture and promotion flow: [Feature Lifecycle](../engineering/FEATURE_LIFECYCLE.md)
- Starting point: [Future Work template](../templates/future-work.md)

Use `fw-NNN-short-slug.md` and the next unused `FW-NNN` ID. Cross-link the
source artifact in the same change. A Future Work item may remain short and
does not require a feature-manifest entry merely to be captured.

FW-034 is reserved in the [preparation archive](../iterations/iteration-003-review/preparation-archive.md); FW-035 is retained by the reconstructed preparation. Check existing artifacts and reservations before allocating the next ID.

- [FW-006 · Generated Target Configuration](fw-006-generated-target-configuration.md#optional-dependency-analysis) includes optional analysis of construction inputs and [generation of UI workload bounds](fw-006-generated-target-configuration.md#optional-ui-workload-bounds).

- [FW-040: Compiler-Specialized View Derivation](fw-040-compiler-specialized-view-derivation.md): candidate investigation for a future performance-focused iteration after runtime-derivation conformance, or earlier on a measured resource problem.
- [FW-042: InlineArray and Span for Fixed Buffer Storage](fw-042-inline-array-and-span-storage-assessment.md): ITERATION-005 I5-01 assessment of tuple-buffer replacement with precise allocation, ownership and lifetime evidence; adoption remains separately gated.

- [FW-047: Independent Host and Application Lifetimes](fw-047-independent-host-and-application-lifetimes.md) asks when a product needs to preserve an initialized Host across application changes.

- [FW-055 · Configuration Identity and Correlation](fw-055-configuration-identity-and-correlation.md) asks when a detached observation needs a way to locate its assembly beyond existing build and run records.

- [FW-056 · Reusable Composition Inputs](fw-056-reusable-composition-inputs.md) covers replaying choices, sharing sizing rules and tracing origins. It separately records when to reconsider retaining checked inputs across calls.

- [FW-057 · Automated Evidence Review](fw-057-automated-evidence-review.md) asks when to automate the identification of checks affected by an override or dependency change.

- [FW-058 · Integration Support Guide](fw-058-integration-support-guide.md) asks how users find the right maintainer and how maintainers publish and transfer support commitments.

- [FW-059 · Support Models and Commitments](fw-059-support-models-and-commitments.md) records options for coverage, ownership and service commitments with the prerequisites for each.

- [FW-060 · Reusable Component Verification](fw-060-reusable-component-verification.md) asks when independent adapters need shared tests, evidence exchange or targeted diagnostics.

- [FW-061 · Preset Storage Overrides](fw-061-preset-storage-overrides.md) asks when a product needs to replace a preset's storage source directly.

- [FW-062 · Bounded Runtime Allocation](fw-062-bounded-runtime-allocation.md) asks when a different allocation schedule can save memory or execution time under the same workload limits.

- [FW-063 · Additional Runtime Profile](fw-063-additional-runtime-profile.md) asks what product evidence would justify a heap-backed implementation.

- [FW-064 · External Allocation Guarantees](fw-064-external-allocation-guarantees.md) asks when a product needs allocation contracts and checks beyond GiftUI.

- [FW-065 · Secondary Frame Failures](fw-065-secondary-frame-failures.md) records when a client might need additional causes from one frame offer.

- [FW-066 · Asynchronous Host Startup](fw-066-asynchronous-host-startup.md) records when a product might need a separate start request or resumable activation.

- [FW-067 · Cooperative Startup Cancellation](fw-067-cooperative-startup-cancellation.md) tracks when stop intent during activation could justify skipping later steps.

- [FW-068 · Raster Operation Coverage](fw-068-raster-operation-coverage.md) asks when a concrete workload could justify revisiting the five required operations.
- [FW-069 · Capability Inspection for Tools](fw-069-capability-inspection.md) defers Q04 option C until a tool needs to inspect or compare effective results.

## Platform-specific graphics and UI

These are independent questions. The current Host accepts contributions for
GiftUI-defined roles. The catalogue remains under GiftUI ownership.

| Capture | Question preserved |
| --- | --- |
| [FW-048 · Frontend semantic extensions](fw-048-frontend-semantic-extensions.md) | Can a platform team add an operation to the standard Frontend while preserving layout, publication and input guarantees? |
| [FW-049 · Replaceable Frontend](fw-049-replaceable-frontend.md) | Can a different Frontend reuse Host Core, Input and Backend through a checked assembly contract? |
| [FW-050 · Provider-defined capability families](fw-050-provider-defined-capability-families.md) | When would suppliers need to introduce a new semantic guarantee into the official resolution process? |
| [FW-053 · Inspectable Component Settings](fw-053-inspectable-component-settings.md) | When do tools need read-only access to selected supplier settings and their origins? |
| [FW-054 · Configurable Component Settings](fw-054-configurable-component-settings.md) | When do tools need a common way to request permitted changes across providers? |

## Vision-related opportunities

These captures originated in the [long-term vision](../VISION.md) discussion.
They preserve specific questions without assigning delivery milestones. Each
item records its own evidence needs and revisit triggers; none depends on
building the whole platform vision first.

| Capture | Question preserved |
| --- | --- |
| [FW-022: Target simulator](fw-022-contract-accurate-embedded-target-simulator.md) | Can production owners support useful target previews and reproducible interaction/capture comparisons? |
| [FW-044: Resource accountability](fw-044-resource-accountability-development-loop.md) | Can predictions, build costs, and runtime observations be compared and attributed for one workload? |
| [FW-052 · Configuration and Resource Advice](fw-052-configuration-and-resource-advice.md) | Which permitted changes could make a configuration fit, and how can a developer verify the suggestion? |
| [FW-007: Realization planning](fw-007-cost-aware-capability-planning.md) | When do measured costs or [competing uses](fw-007-cost-aware-capability-planning.md#competing-uses-at-assembly) justify planning beyond explicit alternatives? |
| [FW-045: Frontends and migration](fw-045-frontend-neutral-migration-platform.md) | What can a representative existing UI or alternate frontend express through GiftUI, and where are the gaps? |
| [FW-035: Generated graphs](fw-035-generated-view-graph-for-interchangeable-frontends.md) | Does a concrete frontend consumer actually need graph generation? |
