"""Disposable model for docs/spikes/spike-076-static-requirement-discovery.md.

H uses one hardware window and one work unit. R uses four work units.
A permits H or R. Leaves are numbered by occurrence, not by component type.
"""

from itertools import product
from math import inf


def summary(node, windows):
    """Least cost for a fixed choice at every occurrence with this budget."""
    if isinstance(node, str):
        if node == "R":
            return 4
        if windows:
            return 1
        return 4 if node == "A" else inf
    op, left, right = node
    if op == "either":
        return max(summary(left, windows), summary(right, windows))
    return min(
        summary(left, n) + summary(right, windows - n)
        for n in range(windows + 1)
    )


def active_sets(op, left, right):
    if op == "either":
        return left + right
    return [a + b for a, b in product(left, right)]


def cost(plan, active, windows):
    needed = sum(plan[i] == "H" for i in active)
    if needed > windows:
        return inf
    return needed + 4 * (len(active) - needed)


def check():
    cases = differences = 0
    for leaves in product("HAR", repeat=4):
        a, b, c, d = leaves
        plans = list(product(*("HR" if x == "A" else x for x in leaves)))
        for top, lhs, rhs in product(("both", "either"), repeat=3):
            root = (top, (lhs, a, b), (rhs, c, d))
            branches = active_sets(
                top, active_sets(lhs, [(0,)], [(1,)]), active_sets(rhs, [(2,)], [(3,)])
            )
            for windows in range(3):
                costs = [[cost(p, branch, windows) for branch in branches] for p in plans]
                fixed = min(map(max, costs))
                adaptive = max(map(min, zip(*costs)))
                assert summary(root, windows) == fixed
                assert adaptive <= fixed
                for budget in range(17):
                    cases += 1
                    differences += adaptive <= budget < fixed
    assert (cases, differences) == (33048, 84)
    print(f"{cases} cases, {differences} require branch-dependent choices")


if __name__ == "__main__":
    assert summary(("both", "A", ("either", "H", "R")), 1) == 8
    check()
