// Disposable SPIKE-077 model. Only the two row banks are costed.
public enum WindowFailure: Error, Equatable {
    case invalidBounds
    case insufficientSlots(required: Int, supplied: Int)
    case oversizedWindow
    case duplicateKey
    case exhaustedGeneration
}

public struct RowSlot {
    fileprivate var key = 0
    fileprivate var incarnation = 0
    fileprivate var generation = 0
    public var value = 0
    public init() {}
}

public struct WindowPlan {
    public let slots: Int
    public let bytes: Int
    public var alignment: Int { MemoryLayout<RowSlot>.alignment }

    public init(visible: Int, overscan: Int) throws {
        guard visible > 0, overscan >= 0 else { throw WindowFailure.invalidBounds }
        let (extra, a) = overscan.multipliedReportingOverflow(by: 2)
        let (rows, b) = visible.addingReportingOverflow(extra)
        let (both, c) = rows.multipliedReportingOverflow(by: 2)
        let (total, d) = both.multipliedReportingOverflow(by: MemoryLayout<RowSlot>.stride)
        guard !(a || b || c || d) else { throw WindowFailure.invalidBounds }
        slots = both
        bytes = total
    }

    // One typed allocation at construction. The default array is for macOS only.
    public func withWindow(
        allocate: (Int) throws -> [RowSlot] = { Array(repeating: RowSlot(), count: $0) },
        _ run: (inout Window) throws -> Void
    ) throws {
        var buffer = try allocate(slots)
        try withWindow(in: buffer.mutableSpan, run)
    }

    public func withWindow(
        in buffer: consuming MutableSpan<RowSlot>,
        _ run: (inout Window) throws -> Void
    ) throws {
        guard buffer.count >= slots else {
            throw WindowFailure.insufficientSlots(required: slots, supplied: buffer.count)
        }
        var window = Window(buffer: consume buffer, capacity: slots / 2)
        try run(&window)
    }
}

public struct Window: ~Copyable, ~Escapable {
    private var buffer: MutableSpan<RowSlot>
    private let capacity: Int
    private var start = 0
    private var count = 0
    private var lastGeneration = 0

    @_lifetime(copy buffer)
    fileprivate init(buffer: consuming MutableSpan<RowSlot>, capacity: Int) {
        self.buffer = consume buffer
        self.capacity = capacity
    }

    // This models pre-publication failure. Input hit-testing and display offers are omitted.
    public mutating func update(
        count nextCount: Int,
        row: (Int) throws -> (key: Int, incarnation: Int, initial: Int)
    ) throws {
        guard nextCount >= 0, nextCount <= capacity else { throw WindowFailure.oversizedWindow }
        let next = capacity - start
        var generation = lastGeneration
        for offset in 0 ..< nextCount {
            let item = try row(offset)
            for i in 0 ..< offset where buffer[next + i].key == item.key {
                throw WindowFailure.duplicateKey
            }
            var slot = RowSlot()
            slot.key = item.key
            slot.incarnation = item.incarnation
            slot.value = item.initial
            for i in 0 ..< count
            where buffer[start + i].key == item.key
                && buffer[start + i].incarnation == item.incarnation
            {
                slot = buffer[start + i]
                break
            }
            if slot.generation == 0 {
                guard generation < Int.max else { throw WindowFailure.exhaustedGeneration }
                generation += 1
                slot.generation = generation
            }
            buffer[next + offset] = slot
        }
        lastGeneration = generation
        start = next
        count = nextCount
    }

    public func binding(at offset: Int) -> Int? {
        guard offset >= 0, offset < count else { return nil }
        return buffer[start + offset].generation
    }

    public subscript(_ offset: Int) -> Int {
        get {
            precondition(offset >= 0 && offset < count)
            return buffer[start + offset].value
        }
        set {
            precondition(offset >= 0 && offset < count)
            buffer[start + offset].value = newValue
        }
    }
}
