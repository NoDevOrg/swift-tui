/// Context threaded through the view tree during rendering.
/// Carries inherited style, key handler registration, focus state, and environment.
public struct RenderContext: @unchecked Sendable {
    public var style: Style
    public var keyHandlerStore: KeyHandlerStore?
    public var focusStore: FocusStore?
    public var isDisabled: Bool
    public var environmentValues: EnvironmentValues

    public init(
        style: Style = .plain,
        keyHandlerStore: KeyHandlerStore? = nil,
        focusStore: FocusStore? = nil,
        isDisabled: Bool = false,
        environmentValues: EnvironmentValues = EnvironmentValues()
    ) {
        self.style = style
        self.keyHandlerStore = keyHandlerStore
        self.focusStore = focusStore
        self.isDisabled = isDisabled
        self.environmentValues = environmentValues
    }
}
