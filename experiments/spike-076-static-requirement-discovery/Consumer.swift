import GiftUI
typealias D = _GiftUIEmptyReadDomain
struct Strict: View {
    typealias Domain = D
    static var _testShape: UInt16 { 1 }
    func _giftUIEvaluate(read: borrowing _GiftUIFrameRead<D>) throws(_GiftUIAccessFailure) -> Text<D> { fatalError() }
}
struct Root: View {
    typealias Domain = D
    let flag: Bool
    func _giftUIEvaluate(read: borrowing _GiftUIFrameRead<D>) throws(_GiftUIAccessFailure) -> some View<D> {
        return try VStack {
            Strict()
            if flag { Strict().padding(2) } else { Text<D>("Idle") }
        }
    }
}
@inline(never) public func pair() -> UInt16 { TupleView<Strict, Strict>._testShape }
@inline(never) public func alternative() -> UInt16 { ConditionalContent<Strict, Strict>._testShape }
@inline(never) public func nested() -> UInt16 { Root._testShape }
@inline(never) public func unknown() -> UInt16 { HStack<Strict>._testShape }
