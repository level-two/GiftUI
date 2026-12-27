import HostProbe

enum Injection: Error, Equatable { case refused, stopAfterEntry }

struct Replay: Runner {
    var toggles = [false, true, true]
    var stopAfterEntry = false
    var entries = 0
    var samples: [UInt16] = []

    mutating func drive(_ session: inout Session) throws {
        entries += 1
        precondition(session.submissions == 0)
        if stopAfterEntry { throw Injection.stopAfterEntry }
        for toggle in toggles { samples.append(session.service(toggle: toggle)) }
        precondition(session.submissions == toggles.count)
    }
}

struct ProductPool: TileAllocator {
    var limit = 1280
    var requests = 0
    var releases = 0
    var returned: [UInt16]?

    mutating func acquire(pixels: Int) throws -> [UInt16] {
        requests += 1
        guard pixels <= limit else { throw Injection.refused }
        if let returned {
            self.returned = nil
            return returned
        }
        return Array(repeating: 0, count: pixels)
    }

    mutating func release(_ buffer: consuming [UInt16]) {
        releases += 1
        returned = buffer
    }
}

func expect<E: Error & Equatable>(_ failure: E, _ attempt: () throws -> Void) {
    do {
        try attempt()
        preconditionFailure("Expected failure")
    } catch { precondition(error as? E == failure) }
}

let screen = Screen(initialPixel: 0)
let desktop = HostConfiguration.desktop
let target = try HostConfiguration(width: 320, rows: 4, rasterLimit: 2560)
precondition(target.rasterBytes == 2560)

var baseline = Replay()
try desktop.run(screen, on: &baseline)
precondition(baseline.samples == [0, 65535, 0])

var pool = ProductPool()
var custom = Replay()
try target.run(screen, raster: &pool, on: &custom)
precondition(custom.samples == baseline.samples && pool.requests == 1 && pool.releases == 1)

var tile = InlineArray<1281, UInt16>(repeating: 42)
var borrowed = Replay()
try target.run(screen, raster: tile.mutableSpan, on: &borrowed)
precondition(borrowed.samples == baseline.samples && tile[1279] == 0 && tile[1280] == 42)
print("Three routes agree", baseline.samples, "raster payload", target.rasterBytes)

var rejected = Replay()
expect(Failure.rasterLimit(requiredBytes: 2560, limitBytes: 2559)) {
    let bad = try HostConfiguration(width: 320, rows: 4, rasterLimit: 2559)
    try bad.run(screen, raster: &pool, on: &rejected)
}
precondition(pool.requests == 1)
expect(Failure.invalidGeometry) { _ = try HostConfiguration(width: Int.max, rows: 2) }
expect(Failure.invalidGeometry) { _ = try HostConfiguration(width: Int.max, rows: 1) }
expect(Failure.invalidGeometry) { _ = try HostConfiguration(width: 0, rows: 1) }

var short = InlineArray<1279, UInt16>(repeating: 42)
let shortage = Failure.rasterGrant(requiredPixels: 1280, offeredPixels: 1279)
expect(shortage) { try target.run(screen, raster: short.mutableSpan, on: &rejected) }
precondition(short[0] == 42)
var denied = ProductPool(limit: 1279)
expect(Injection.refused) { try target.run(screen, raster: &denied, on: &rejected) }
precondition(denied.requests == 1 && denied.releases == 0)
var stale = ProductPool(returned: Array(repeating: 0, count: 1279))
expect(shortage) { try target.run(screen, raster: &stale, on: &rejected) }
precondition(stale.requests == 1 && stale.releases == 1 && rejected.entries == 0)
print("Rejected limit, invalid geometry, short loan, refusal and short grant")

var stopped = Replay(stopAfterEntry: true)
expect(Injection.stopAfterEntry) { try target.run(screen, raster: &pool, on: &stopped) }
precondition(stopped.entries == 1 && stopped.samples.isEmpty && pool.releases == 2)
var restarted = Replay(toggles: [true])
try target.run(screen, raster: &pool, on: &restarted)
precondition(restarted.samples == [65535] && pool.requests == 3 && pool.releases == 3)
var repeatRun = Replay()
try target.run(screen, raster: tile.mutableSpan, on: &repeatRun)
precondition(repeatRun.samples == baseline.samples)
print("Runner failure before first service, release and reuse passed")

// A product that owns the pool also drives UI and unrelated work.
struct Product: Runner {
    var pool = ProductPool()
    var sample: UInt16?

    mutating func drive(_ session: inout Session) throws {
        let scratch = try pool.acquire(pixels: 8)
        precondition(scratch.count == 8)
        pool.release(scratch)
        sample = session.service(toggle: false)
    }

    mutating func run(_ config: HostConfiguration, _ screen: Screen) throws {
        #if OVERLAP
        try config.run(screen, raster: &pool, on: &self)
        #else
        var tile = try pool.acquire(pixels: config.pixels)
        defer { pool.release(tile) }
        try config.run(screen, raster: tile.mutableSpan, on: &self)
        #endif
    }
}

var product = Product()
try product.run(target, screen)
precondition(product.sample == 0 && product.pool.requests == 2 && product.pool.releases == 2)
print("A separate tile keeps the product pool usable during drive")
