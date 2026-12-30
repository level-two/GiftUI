---
id: SPIKE-076
feature: external-application-integration
title: Static Requirement Discovery from View Types
status: completed
authors:
  - codex
created: 2026-12-26
updated: 2026-12-29
source:
  - RFC-013
related_future_work:
  - FW-006
  - FW-051
related_explorations: []
related_spikes: []
promoted_to: []
supersedes: []
superseded_by: []
target_milestone: null
---

# SPIKE-076: Static Requirement Discovery from View Types

Evidence for [RFC-013 Q04](../rfcs/rfc-013-external-application-and-backend-integration.md#ui-requirements-and-conditional-use).
The [review](../reviews/rfc-013/q04/public-contract.md) discusses implications
for the API. No protocol change is approved.

## Target Questions

- Can an application recover a bound for sibling and conditional uses
  from inferred types without creating the root or running a body?
- Which facts survive opaque returns, module boundaries and optimization?
- Does a feasible choice for every branch imply a fixed feasible choice
  across branches? Which limits are needed for discovery itself?

## Bounds / Stop Conditions

Local macOS arm64, Swift 6.4, repository source at `735f7f04`. Stop after
the four scalar cases, negative controls and finite four-leaf comparison.
No connected device, product change, full scrolling implementation or
allocation qualification. All prototype code is disposable.

## Method

In a copy of GiftUI, add a static `UInt16` requirement to `View` with a
default delegated to `Body`. Specialize known containers and leaves.
Use addition for simultaneous strict users and maximum for mutually
exclusive ones. Forward the test modifier's content. Reserve `UInt16.max`
for unknown or overflow. This particular bound assumes identical exclusive
windows and release between branches. It does not encode geometry, access
rights, policy or general compatibility.

Compile a separate application module against ordinary and inlinable
rules. Compare runtime answers with optimized Swift Intermediate Language
(SIL). Independently compare a scalar resource summary to enumeration of
all fixed assignments and to assignments chosen after learning the branch.

## Reproduction

Run from the repository root with the local Swift 6.4 macOS toolchain,
Xcode SDK and Python 3, with Python assertions enabled.

```sh
python3 experiments/spike-076-static-requirement-discovery/run.py
python3 experiments/spike-076-static-requirement-discovery/branches.py
ruby scripts/contracts/check-spec-015-generated-workload.rb
```

The [Swift runner](../../experiments/spike-076-static-requirement-discovery/run.py)
creates a fresh directory under `.build` and prints its path. It omits the
unused ObservableStateHost macro declaration in the copy. Inspect `pair`,
`alternative`, `nested` and `unknown` in both `Consumer.sil` files.
The [enumerator](../../experiments/spike-076-static-requirement-discovery/branches.py)
checks each result against a separate brute-force computation.

Additional independent controls below were performed in temporary copies.
The two runners above do not run these controls.

| Control | Reproduction outline | Observation |
| --- | --- | --- |
| Cross-module opacity | Return a private `Marker<V>: View, HasHints` from a public generic helper. Pass its function reference to a consumer requiring the return type to conform to both protocols. Compare `some View<V.Domain>` with `some View<V.Domain> & HasHints`. | Only the latter satisfied the extra constraint. Changing the vendor's build flag changed its hint from 1 to 2 with unchanged consumer source. |
| Source lowering | Use `GiftUIMacros-tool --lower-source` with module ProbeSchema, domain ProbeDomain, empty imports, models and calls. In a Demo view return `Text("Hi")`, then wrap it in `badge(...)` or `ScrollView { ... }`. | The first produced a typed evaluation function. Both unlisted calls failed with unsupported call/effect. This tested the lowerer only. |
| Recursive type | Walk the possible children of a custom view that includes itself under `if remaining > 0` with padding. Test optional and if/else forms with a Text leaf, initial value zero and depth limit 32. | Both exhausted depth without executing the body. The value ending recursion is invisible to the type walker. |
| Wide traversal | Recursively expand both children of ten nested `ConditionalContent<V,V>` wrappers over Text. Charge one visit per occurrence. | 2,047 visits at depth 11. A separate budget of 128 stopped at 128. Results agreed under `-Onone` and `-O`. |
| Client implementation | Override a public static visitor in the client to increment a counter and immediately return success above an unsupported HStack. | The callback ran and skipped its child. A static method alone establishes neither purity nor completeness. |

## Results

Both Swift builds returned `2 1 2 65535`. No body was needed.

| Input | Bound | Ordinary optimized client SIL | With inlinable rules |
| --- | ---: | --- | --- |
| Two simultaneous Strict leaves | 2 | Call | Literal 2 |
| Either Strict leaf | 1 | Call | Literal 1 |
| Strict next to a choice of padded Strict or Text | 2 | Call | A witness call remains for the opaque padding result |
| HStack without a test rule | Unknown | Call | Literal sentinel |

The type is inferred at compile time. Constant folding of the entire
calculation is not guaranteed. A static build cannot rely on elimination
of these calls for its correctness or resource guarantees.

**Branch comparison.** Let H require one window and one work unit, R
require no window and four units, and A permit either. With one window,
`A + either(H, R)` needs five units in either active branch if A can
change. With A fixed, selecting H for A conflicts with the H branch.
Selecting R for A requires eight units in the R branch.

The model used 81 assignments of H/R/A to four leaves, eight combinations
of simultaneous/alternative internal nodes, 0–2 windows and 0–16 work
units. For all 33,048 cases the bounded summary matched exhaustive fixed
assignments. In 84 cases only a branch-dependent allocation fit. There
were no cases in the opposite direction. These counts describe the model,
not the frequency of any workload in real applications.

For a fixed choice, each subtree can report minimum work for each window
budget. Siblings divide that budget and minimize the sum. Alternatives
share the budget and take the larger cost. This checks feasibility only.
Minimum work does not replace the client's ordered preferences.

**Existing application.** [Signal Analyzer](../../Sources/SignalAnalyzerPresentation/SignalAnalyzerView.swift)
contains four occurrences of the same channel view type. Its
[workload](../../Tests/ContractFixtures/SPEC015/signal-analyzer-workload.tsv)
has five Canvas occurrences, two static callable cases, 48 semantic nodes
and 126 structural occurrences as bounds. The generated workload check
passed for four manifests and 52 exact fields per preset. It checks
agreement with fixture inputs, not coverage of all possible UI behavior.

## Limitations

The extra protocol member and toy scalar are experimental. The method is
not proven for Embedded Swift, all modifiers, arbitrary helpers, capture
sizes, content-dependent geometry or command counts. The model assumes
instantaneous release between branches. Overlap changes the bound.
No conclusion about elapsed time, memory, flash or optimal policy follows.

## Disposition

Feed the bounded type summary and failure cases into Q04. The maintainer selected fixed choices at
Host assembly. [FW-051](../future-work/fw-051-component-reselection.md)
records when to revisit live reselection. Compare generated trusted rules
with explicit evidence for opaque components. The experiment does not
authorize generating a second topology or trusting user callbacks.

**29 December 2026.** [Option C](../reviews/rfc-013/q04/public-contract.md#граница-декларации-требований-ui)
permits type hints with supplementary guarantees. [FW-006](../future-work/fw-006-generated-target-configuration.md#optional-ui-workload-bounds)
records triggers for evaluating generated bounds. The experimental results
above are unchanged.

## References

- [SPEC-006 runtime identity](../specs/spec-006-declarative-view-semantics.md#runtime-records-and-exact-identity)
- [SPEC-015 workload](../specs/spec-015-host-configuration.md#schema-4-runtime-workload-and-validation)
- [Finite source lowering](../../Sources/GiftUIMacros/FiniteSourceLowering.swift)
- [Workload generator](../../scripts/contracts/generate-spec-015-workload.rb)
