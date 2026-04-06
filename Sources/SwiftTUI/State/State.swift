/// A property wrapper that provides mutable state for a view.
///
/// State persists across re-renders because it uses a reference-type Box internally.
/// The root view struct is captured by Application's render closure, so the Box
/// reference survives across re-evaluations of `body`.
///
/// Setting the wrapped value triggers a re-render via `RenderFlag.needsRender`.
@propertyWrapper
public struct State<Value>: @unchecked Sendable {
    private let box: Box

    private final class Box: @unchecked Sendable {
        var value: Value
        init(_ value: Value) { self.value = value }
    }

    public init(wrappedValue: Value) {
        self.box = Box(wrappedValue)
    }

    public var wrappedValue: Value {
        get { box.value }
        nonmutating set {
            box.value = newValue
            RenderFlag.needsRender = true
        }
    }

    public var projectedValue: Binding<Value> {
        Binding(
            get: { box.value },
            set: { newValue in
                box.value = newValue
                RenderFlag.needsRender = true
            }
        )
    }
}
