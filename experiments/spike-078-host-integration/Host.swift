// Disposable macOS model. Only one RGB565 raster reservation is represented.
public enum Failure: Error, Equatable {
    case invalidGeometry
    case rasterLimit(requiredBytes: Int, limitBytes: Int)
    case rasterGrant(requiredPixels: Int, offeredPixels: Int)
}

public struct Screen {
    public let initialPixel: UInt16
    public init(initialPixel: UInt16) { self.initialPixel = initialPixel }
}

public protocol TileAllocator {
    mutating func acquire(pixels: Int) throws -> [UInt16]
    mutating func release(_ buffer: consuming [UInt16])
}

// The runner owns loop policy and recording. No frame is generated on entry.
public protocol Runner {
    mutating func drive(_ session: inout Session) throws
}

public struct Session: ~Copyable, ~Escapable {
    private var tile: MutableSpan<UInt16>
    private var pixel: UInt16
    public let pixels: Int
    public private(set) var submissions = 0

    @_lifetime(copy tile)
    fileprivate init(_ screen: Screen, tile: consuming MutableSpan<UInt16>, pixels: Int) {
        self.tile = consume tile
        self.pixels = pixels
        pixel = screen.initialPixel
    }

    // One ordinary opportunity. A single uniform tile stands in for the display.
    public mutating func service(toggle: Bool) -> UInt16 {
        if toggle { pixel = ~pixel }
        for i in 0 ..< pixels { tile[i] = pixel }
        submissions += 1
        return tile[pixels - 1]
    }
}

public struct HostConfiguration: Sendable {
    public let pixels: Int
    public let rasterBytes: Int

    public init(width: Int, rows: Int, rasterLimit: Int? = nil) throws {
        let (count, overflow) = width.multipliedReportingOverflow(by: rows)
        let (bytes, tooLarge) = count.multipliedReportingOverflow(by: MemoryLayout<UInt16>.stride)
        guard width > 0, rows > 0, !overflow, !tooLarge else { throw Failure.invalidGeometry }
        if let rasterLimit, bytes > rasterLimit {
            throw Failure.rasterLimit(requiredBytes: bytes, limitBytes: rasterLimit)
        }
        pixels = count
        rasterBytes = bytes
    }

    public static let desktop = try! HostConfiguration(width: 320, rows: 4)

    public func run(_ screen: Screen, on runner: inout some Runner) throws {
        var tile = Array(repeating: UInt16(0), count: pixels)
        try run(screen, raster: tile.mutableSpan, on: &runner)
    }

    public func run(
        _ screen: Screen, raster: inout some TileAllocator, on runner: inout some Runner
    ) throws {
        var tile = try raster.acquire(pixels: pixels)
        defer { raster.release(tile) }
        try run(screen, raster: tile.mutableSpan, on: &runner)
    }

    public func run(
        _ screen: Screen, raster: consuming MutableSpan<UInt16>, on runner: inout some Runner
    ) throws {
        guard raster.count >= pixels else {
            throw Failure.rasterGrant(requiredPixels: pixels, offeredPixels: raster.count)
        }
        var session = Session(screen, tile: consume raster, pixels: pixels)
        try runner.drive(&session)
    }
}
