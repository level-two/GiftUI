---
id: FW-038
feature: giftui-mvp-architecture
title: Scoped Contract Validation Cost
status: captured
authors:
  - codex
created: 2026-10-14
updated: 2026-12-27
source:
  - docs/iterations/iteration-003-dev-ux-improvement.md
  - SPEC-015
  - RFC-013
  - docs/iterations/iteration-004-backend-and-application-integration.md
related_future_work:
  - FW-037
  - FW-039
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-038: Scoped Contract Validation Cost

## Observation / Opportunity

Repeated compiler invocations and duplicated fixtures can make focused
validation expensive. Measure the supported consumer build and owner checks
separately. Identify which inputs, targets and checks actually differ.

## Why Deferred

[ITERATION-004](../iterations/iteration-004-backend-and-application-integration.md#preparation-before-host-implementation)
removes obsolete infrastructure. The cost of the new checks is unknown.

## Potential Value

Share identical compilation work while keeping independent oracles,
target coverage and actionable failure diagnostics.

## Current Non-goals

No new test runner, evidence registry or required reconstruction of old tests.

## Revisit Triggers

A retained integration shows a repeatable validation bottleneck. Compare
focused and full cold and warm runs with the same toolchain and inputs.

## Disposition

Captured. Reconsider only with evidence from a current consumer.
