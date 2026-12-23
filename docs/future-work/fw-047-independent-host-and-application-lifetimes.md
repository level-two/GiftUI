---
id: FW-047
feature: external-application-integration
title: Independent Host and Application Lifetimes
status: captured
authors:
  - codex
created: 2026-12-22
updated: 2026-12-22
source:
  - RFC-013
related_future_work: []
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# FW-047: Independent Host and Application Lifetimes

## Observation / Opportunity

RFC-013 allows infrastructure to become ready before first UI derivation.
Could a product later retire one application's bindings and attach another
while preserving the initialized Host and display?

## Why Deferred

The current substitution checks construct a fresh session. The absence of
a first publication gives no proof that an old root, accepted output,
registrations, input sequences or resource loans can safely be replaced.

## Potential Value

A simulator could reload an application or a product could keep an expensive
device binding across application changes.

## Current Non-goals

No public mount or unmount API, live replacement, new session phase, dynamic
loading, root reuse or change to the Static storage contract.

## Revisit Triggers

Revisit when a consumer demonstrates a need to retain the same Host across
applications and a fresh session with product-owned devices is insufficient.
Compare costs and prove workload revalidation, lossless state transfer where
required, retirement of old callbacks and writes, and rejection of stale
input before any new binding gains authority.

## Disposition

Captured for a separate decision. The first UI step and safe shutdown before
that step remain part of RFC-013.

## References

- [RFC-013, first frame after startup](../rfcs/rfc-013-external-application-and-backend-integration.md#first-frame-after-startup)
- [Frontend assessment](../reviews/rfc-013/checkpoint-6/frontend.md)
