---
id: FW-059
feature: external-application-integration
title: Support Models and Commitments
status: captured
authors:
  - codex
created: 2026-12-27
updated: 2026-12-27
source:
  - RFC-013
related_future_work:
  - FW-058
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-059: Support Models and Commitments

## Observation / Opportunity

An application author may want a tested starting point. A product team
may also need someone to investigate a regression after an upgrade. A
successful run establishes an observation under its recorded conditions.
An ongoing commitment requires an owner willing and able to make it.

## Why Deferred

GiftUI is moving from proof of concept toward MVP. Q05 defines the minimum
meaning of a future support claim. No release needs a formal support
program today.

## Potential Value

Select coverage and commitment independently. For example, a vendor could
maintain one named package while the lab publishes results for other boards
without committing to maintain them.

## Enablers

### Coverage and ownership

| Candidate model | What it offers | What would enable it |
| --- | --- | --- |
| Technical compatibility only | Integrators assemble their own stack and assess declared constraints. | Public component contracts, reproducible assembly and diagnostics identifying the limiting participant. |
| Verified configurations | QA or a lab publishes scoped results for a particular build and workload. | Repeatable checks, target profile, relevant device observations, dates and limitations. |
| Official reference support | GiftUI maintains selected combinations from its Generic Reference Integrations. | A willing configuration owner, access to the targets, evidence for covered overrides, a reporting route and release authority. |
| Distributed support | Vendors or community maintainers support their own integrations independently. | Versioned packages using public contracts, reproducible checks, clear reporting boundaries and a demonstrated release handoff. |
| Certification | Independent providers demonstrate conformance against shared criteria. | Demand from multiple providers, stable criteria, a repeatable suite, independent review capacity and rules for renewal and withdrawal. Certification alone says nothing about who takes a regression report. |

### Depth of commitment

| Candidate | Possible promise | What would enable it |
| --- | --- | --- |
| Best effort | Accept reports and investigate as capacity allows. Describe assistance as best effort if the six Q05 conditions cannot be met. | A reachable contact and an explicit account of the limits of help. |
| Maintained | Meet the Q05 minimum and add a published review or test cadence where useful. | An owner able to reproduce failures, recurring access to hardware and time for retesting and communicating changes. |
| Release guaranteed | Require covered combinations to pass specified blocking checks before publishing a covered release. | Stable release criteria, reliable test capacity, an authorized release decision maker and a policy for unavailable hardware or failed checks. |

## Current Non-goals

No assignment of maintainers, service deadlines, certification program,
release gate, support registry or Host status API. These options add no
requirements to existing iterations.

## Revisit Triggers

- An owner prepares the first claim for a named integration and can
  exercise the reporting and retest path.
- An independent package needs a clear handoff for a cross-component
  regression or several suppliers request common conformance criteria.
- A consumer needs predictable release coverage and the project has
  evidence of the cost and reliability of the relevant checks.

## Disposition

Captured without a milestone. Revisit only the option implicated by the
trigger. Start with one concrete integration and one report of a regression.

## References

- [RFC-013 · Support claims and responsibilities](../rfcs/rfc-013-external-application-and-backend-integration.md#support-claims-and-responsibilities)
- [Q05 · Minimum commitments](../reviews/rfc-013/q05/README.md#минимум-обязательств)
- [FW-058 · Integration Support Guide](fw-058-integration-support-guide.md)
