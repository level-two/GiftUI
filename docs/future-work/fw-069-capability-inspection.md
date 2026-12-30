---
id: FW-069
feature: external-application-integration
title: Capability Inspection for Tools
status: captured
authors:
  - codex
created: 2026-12-30
updated: 2026-12-30
source:
  - RFC-013
  - RFC-006
  - RFC-002
related_future_work:
  - FW-055
  - FW-056
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-069: Capability Inspection for Tools

## Observation / Opportunity

On 30 December 2026 Eugene chose Q04 option C for development with the
first tool that needs it. A tool could read bounded results from a real
assembly or inspect supplied facts without constructing a Host. Determine
the smallest useful projection with that consumer. An observation grants
no right to construct, activate or use a session.

## Why Deferred

At `5c6736ca` RFC-013 proposed an independent Inspect operation and RFC-006
considered a typed façade. Setup already has to check every declared use,
report permitted substitutions and reject unmet needs. Those duties do
not require a general inspection API or a second lifetime for a report.
A tool will determine which facts it needs and when it can consume them.

## Potential Value

In the EI-006 upgrade check, replace a scrolling adapter with a region-only
adapter. Content C runs silently with either. A comparison should still
reveal the lost capability where the facts establish it. Compare effective
limits as well as support. Distinguish an unperformed probe, a failed read
and confirmed absence. An off-board model cannot establish device behavior.

## Enablers

- Reuse the same bounded owner facts, resolution and requirement evaluation.
  Compare identical inputs, policy, workload and evidence in the application,
  tool and Test Host. Preserve actual overrides and the probed binding.
- Keep the effective result, per-use choices and operational health distinct.
  Compare observed assembly results with predictions. Keep history, formatting
  and comparisons in the tool. Measure any device-side cost on Static.
- Recheck current inputs on every assembly. Inspection cannot supply a
  reusable verdict or cause a second resolution inside assembly.

## Current Non-goals

No inspection entry point, public snapshot, persistent selection log,
configuration ID, UI availability query or new Host Core duty in I4.
The existing setup outcomes, internal lifetimes and PROPOSAL-007 evidence
obligations remain in force. Tool agreement still requires actual evidence.

## Substitution notices

On 30 December the maintainer also deferred the delivery mechanism.
The B+C example specifies what the caller should learn. It does not
justify a general notification API, queue or retained history. Reuse
the selected alternative and limiting facts when a consumer needs them.
A notice cannot replace the first blocking failure.

## Revisit Triggers

- A supported component first needs to report an actual substitution
  to an integration. Use that case to determine delivery. Address multiple
  notices or a subsequent failure only if the workload exhibits them.
- A configuration tool, test harness or simulator needs to compare effective
  results across an override or reproduce a probe-dependent result.
- An EI-006 review cannot establish a changed capability or limiting
  participant from the integration's existing results and release records.

## Disposition

Captured without a milestone. Revisit each need with its first concrete consumer.
Review the affected SPEC-002/003/004/015 contracts before adoption.

## References

- [PROPOSAL-007 evidence](../proposals/proposal-007-external-application-integration.md#evidence-for-each-host-obligation)
- [RFC-013 setup outcomes](../rfcs/rfc-013-external-application-and-backend-integration.md#declared-needs-and-setup-outcomes)
- [RFC-006 results](../rfcs/rfc-006-capability-system-architecture.md#q04-public-result-proposal)
- [RFC-002 portable UI](../rfcs/rfc-002-giftui-mvp-layered-architecture.md#portable-ui-declarations)
- [Q04 review](../reviews/rfc-013/q04/public-contract.md#результаты-для-инструментов)
