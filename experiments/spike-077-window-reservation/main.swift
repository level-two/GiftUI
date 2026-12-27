import WindowProbe

enum Control: Error { case noGrant, incompleteCandidate }

func exercise(_ window: inout Window) throws {
    // A logical feed, generated on demand. No array of 100,000 items.
    let total = 100_000
    let width = 14
    var drafts: [Int: Int] = [:]
    for first in 0 ... (total - width) {
        try window.update(count: width) { i in (first + i, 1, 0) }
        if first == 0 { window[3] = 77 }
        if first == 1 { precondition(window[2] == 77) }
        if first == 3 { drafts[3] = window[0] }
        precondition(window.binding(at: width - 1) == first + width)
    }
    precondition(window.binding(at: 13) == total)
    // An offscreen edit survives only via the application model.
    try window.update(count: width) { i in (i, 1, 0) }
    precondition(window[3] == 0)
    try window.update(count: width) { i in (50_000 + i, 1, 0) }
    try window.update(count: width) { i in (i, 1, drafts[i] ?? 0) }
    precondition(window[3] == 77)
    let pressed = window.binding(at: 3)!
    try window.update(count: width) { i in (13 - i, 1, 0) }
    precondition(window.binding(at: 3) != pressed)
    precondition(window.binding(at: 10) == pressed && window[10] == 77)
    do {
        try window.update(count: width) { i in
            if i == 12 { throw Control.incompleteCandidate }
            return (1000 + i, 1, 0)
        }
        preconditionFailure()
    } catch Control.incompleteCandidate {}
    do {
        try window.update(count: 2) { _ in (4, 1, 0) }
        preconditionFailure()
    } catch WindowFailure.duplicateKey {}
    do {
        try window.update(count: 15) { _ in preconditionFailure() }
        preconditionFailure()
    } catch WindowFailure.oversizedWindow {}
    precondition(window.binding(at: 10) == pressed && window[10] == 77)
    try window.update(count: 1) { _ in (3, 2, 0) }
    precondition(window.binding(at: 0) != pressed && window[0] == 0)
    let replacement = window.binding(at: 0)!
    try window.update(count: 0) { _ in preconditionFailure() }
    try window.update(count: 1) { _ in (3, 2, 0) }
    precondition(window.binding(at: 0) != replacement)
}

func checkIntegration() throws {
    let plan = try WindowPlan(visible: 10, overscan: 2)
    print("slots=\(plan.slots) bytes=\(plan.bytes) alignment=\(plan.alignment)")
    precondition(plan.slots == 28)
    try plan.withWindow(exercise)

    var requests = 0
    try plan.withWindow(
        allocate: { count in
            requests += 1
            guard count <= 28 else { throw Control.noGrant }
            return Array(repeating: RowSlot(), count: count)
        }, exercise)
    precondition(requests == 1)

    var board = InlineArray<28, RowSlot>(repeating: RowSlot())
    try plan.withWindow(in: board.mutableSpan, exercise)
    print("3 routes x 99,987 sliding windows plus jumps, edits, rejection and reuse passed")

    var small = InlineArray<27, RowSlot>(repeating: RowSlot())
    do {
        try plan.withWindow(in: small.mutableSpan) { _ in preconditionFailure() }
        preconditionFailure()
    } catch WindowFailure.insufficientSlots(required: 28, supplied: 27) {}
    do {
        try plan.withWindow(allocate: { _ in throw Control.noGrant }) { _ in preconditionFailure() }
        preconditionFailure()
    } catch Control.noGrant {}
    for pair in [(0, 0), (10, -1), (Int.max, 1), (1, Int.max), (Int.max / 4, 0)] {
        do {
            _ = try WindowPlan(visible: pair.0, overscan: pair.1)
            preconditionFailure()
        } catch WindowFailure.invalidBounds {}
    }
    print("short buffer, allocation refusal, invalid bounds and overflow rejected")
}

try checkIntegration()
