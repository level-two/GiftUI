# Scope amendment to PROPOSAL-007 · External Application and Backend Integration

**Proposed for maintainer acceptance · 25 November 2026**

**Requested decision.** Accept the scope changes below and use the [consolidated Proposal](proposal-007-external-application-integration.md) as the working text. Continue to design the Host against all ten roles.

## Baseline

On 5 October 2026 the maintainer accepted external application and backend integration with outcomes EI-001–005. They cover a clean external consumer, an external recording adapter, reduced setup against a reproduced control, behavioral and resource compatibility on four target configurations, and usable integration guides.

## Scope changes

| Subject | Change relative to the accepted baseline | Consequence |
| --- | --- | --- |
| Configured Host | Give generic integration, maintained presets and custom firmware assembly a common lifecycle. Require effective capabilities, declared resource reservations and a reproducible profile for each assembly. | The external counter and Signal Analyzer should both adopt this path. The RFC determines extension points, ownership and diagnostics. |
| Review perspectives | Use ten roles spanning application development, hardware integration, QA, vendors and maintainers. | Each role contributes a concrete review case. |
| EI-006 | Add composition of a board preset with another supplier’s adapter, peripheral override, off-board replay and revalidation after an update. | An integrator can identify which verification and support claims still apply. |
| EI-007 | Exercise one adapter with two transports while keeping its source and the portable application unchanged. | The vendor demonstrates reuse and verifies buffer release on both transports. |
| EI-008 | Transfer release authority to a successor who reproduces checks, releases an update and verifies it from an external consumer. | A local release rehearsal can establish maintainability. |
| Measured consumer ceilings | Replace the requirement to set measured flash, RAM and stack ceilings before implementation with a requirement to declare owners, capacities, lifetimes, aliases and unknown costs. | Numerical budgets and instrumentation move to resource-accountability and optimization work. Finite zero-heap Static execution still applies. EI-003 still requires a matched setup comparison. |
| Simulator | Retain the existing Future Work boundary. Use a controllable Test Host and recording adapter for software observations. | Hardware fidelity and a product simulator remain Vision. This clarification adds no simulator delivery commitment. |

## Disposition

The original acceptance remains the authority for EI-001–005 and the original constraints until this amendment is accepted. Acceptance of the amendment would adopt the revised Host obligations and resource policy. It would add EI-006–008 to feature-level outcomes.

Record the maintainer’s decision and date here upon review. RFC approval, ADR acceptance and specification approval retain their own gates.
