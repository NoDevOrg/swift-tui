/// Global flag for triggering re-renders when state changes.
public enum RenderFlag {
    nonisolated(unsafe) public static var needsRender: Bool = false
}
