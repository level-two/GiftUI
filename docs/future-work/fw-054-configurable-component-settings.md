---
id: FW-054
feature: external-application-integration
title: Configurable Component Settings
status: captured
authors:
  - codex
created: 2026-12-26
updated: 2026-12-27
source:
  - RFC-013
related_future_work:
  - FW-052
  - FW-053
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-054: Configurable Component Settings

## Observation / Opportunity

A tool such as Advice could ask a supplier to vary an allowed setting in
a new assembly request. For example, an integrator might permit changing
tile height while fixing the display, transport and memory budget.

## Why Deferred

Integrators can already express changes through supplier-specific typed
options or replacement in the working model. Advice could start by comparing
whole variants. Generic editing adds questions of authority and constraints.

## Potential Value

Let tools try a reproducible change across providers while preserving
explicit limits and the original request.

## Enablers

- Keep typed product inputs separate from the immutable result. Reuse
  normal composition and validation for each change.
- If revisited, test supplier-declared operations with versioned semantics,
  allowed ranges, dependent constraints and explicit integrator permission.
  Check rejection of a forbidden change and replay of an allowed one.
  A narrow operation could work without general inspection. Read access
  alone grants no permission to edit.

## Current Non-goals

No universal setters, mutation of a live Host, automatic changes to fixed
inputs or reuse of a previous validation verdict. No search in the validator.

## Revisit Triggers

A tool needs to vary a permitted setting across multiple providers and
cannot do so through named variants or typed options without duplicating
provider-specific rules.

## Disposition

Captured without a milestone. First compare one permitted adjustment and
one prohibited adjustment across two providers.

## References

- [RFC-013 · Composition inputs and effective configuration](../rfcs/rfc-013-external-application-and-backend-integration.md#composition-inputs-and-effective-configuration)
- [Q05 · Opaque](../reviews/rfc-013/q05/README.md#граница-opaque)
- [FW-052 · Configuration and Resource Advice](fw-052-configuration-and-resource-advice.md)
- [FW-053 · Inspectable Component Settings](fw-053-inspectable-component-settings.md)
