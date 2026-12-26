public extension View {
    static var _testShape: UInt16 { Body._testShape }
}
extension Never { public static var _testShape: UInt16 { .max } }
extension Text { public static var _testShape: UInt16 { 0 } }
extension VStack { public static var _testShape: UInt16 { Content._testShape } }
extension TupleView { public static var _testShape: UInt16 {
    let (n, overflow) = A._testShape.addingReportingOverflow(B._testShape)
    return overflow ? .max : n
} }
extension ConditionalContent { public static var _testShape: UInt16 { max(First._testShape, Second._testShape) } }
extension GiftUILayoutModifiedContent { public static var _testShape: UInt16 { Content._testShape } }
