---
id: FW-058
feature: external-application-integration
title: Integration Support Guide
status: captured
authors:
  - codex
created: 2026-12-27
updated: 2026-12-27
source:
  - RFC-013
related_future_work:
  - FW-059
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-058: Integration Support Guide

## Observation / Opportunity

When a display freezes on touch, a user needs to know where to report
the failure before knowing which component caused it. A board vendor can
own the integration and its release while another team supplies the driver.

## Why Deferred

RFC-013 records six conditions for a future claim. At the transition from
proof of concept to MVP there is no support assignment to document. Wait
for an actual integration, maintainer and audience before writing a guide.

## Potential Value

Start with one public guide. Explain how a consumer finds coverage and
reports a problem, how a maintainer reassesses an override and how a
successor acquires evidence and release authority. Link to the integration's
versioned documentation for actual combinations, checks, limits and contacts.

## Enablers

Use the distinction between component guarantees, test results, configuration
maintenance and release authority. Exercise the guide with the existing
EI-005/006/008 setup, override and handoff scenarios.

## Current Non-goals

No new Host API, support registry, service level, release gate or assignment
of duties to a vendor by virtue of supplying a component.

## Revisit Triggers

- An integration owner is preparing the first public support statement.
- A second maintainer needs to take over an integration or a user cannot
  determine who handles a failure across components.

## Disposition

Captured without a milestone. Try the guide on one reference integration
and one independently maintained package before adding role-specific guides.

## References

- [RFC-013 · Support claims and responsibilities](../rfcs/rfc-013-external-application-and-backend-integration.md#support-claims-and-responsibilities)
- [Q05 · Audiences and duties](../reviews/rfc-013/q05/README.md#аудитории-и-обязанности)
- [FW-059 · Support Models and Commitments](fw-059-support-models-and-commitments.md)
- [Vision · Independent maintainers](../VISION.md#open-hardware-support-to-independent-maintainers)
