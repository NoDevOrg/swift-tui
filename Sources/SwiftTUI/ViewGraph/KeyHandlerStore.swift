/// Collects key event handlers during the render pass and dispatches events to them.
public final class KeyHandlerStore: @unchecked Sendable {
    private var handlers: [(KeyEvent) -> Void] = []

    public init() {}

    /// Register a key event handler (called during render).
    public func register(_ handler: @escaping (KeyEvent) -> Void) {
        handlers.append(handler)
    }

    /// Dispatch a key event to all registered handlers.
    public func dispatch(_ event: KeyEvent) {
        for handler in handlers {
            handler(event)
        }
    }

    /// Clear all handlers (called before each re-render).
    public func clear() {
        handlers.removeAll()
    }

    /// Whether any handlers are registered.
    public var hasHandlers: Bool {
        !handlers.isEmpty
    }
}
