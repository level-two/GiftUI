# RFCs

RFCs explore how an accepted Proposal should be solved. They preserve design
reasoning, alternatives, trade-offs, and open questions but are not
implementation contracts.

- Canonical semantics and statuses: [Documentation Rules](../engineering/DOCUMENTATION_RULES.md)
- Lifecycle gates: [Feature Lifecycle](../engineering/FEATURE_LIFECYCLE.md)
- Starting point: [RFC template](../templates/rfc.md)

Use filenames of the form `rfc-NNN-short-slug.md`. An RFC requires an accepted
Proposal and must be added to `docs/features.yaml`.

When review exposes a valuable question or optimization outside current scope,
capture it under [Future Work](../future-work/README.md) or
[Explorations](../explorations/README.md) and cross-link it from the RFC.
Keep any decision required for RFC coherence as an open approval blocker.

[RFC-013](rfc-013-external-application-and-backend-integration.md) remains a draft design-reconsideration record; original candidate designs are archived.

## RFC-013 companion review — 2026-11-28

RFC-002, RFC-003, RFC-005 and RFC-006 are reopened as `draft` at explicit
maintainer direction for narrowly scoped RFC-013 companion amendments. Their
prior approved text/provenance is preserved; accepted ADRs and approved Specs
remain unchanged. See the [amendment record](../reviews/rfc-013/answers-and-companion-amendments.md).
