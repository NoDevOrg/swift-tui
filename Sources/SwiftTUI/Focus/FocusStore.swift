/// Manages an ordered ring of focusable views for Tab navigation,
/// and scroll offset persistence for ScrollViews.
///
/// During each render pass, interactive controls call `register()` to join the ring.
/// Tab/Shift-Tab advance the focused index. Controls check `isFocused(_:)` in their
/// key handlers to decide whether to respond to input.
public final class FocusStore: @unchecked Sendable {
    /// Focus IDs in registration order (rebuilt each frame).
    private var ring: [Int] = []

    /// Current position in the ring.
    private var focusedIndex: Int = 0

    /// Counter for assigning sequential IDs during render.
    private var nextId: Int = 0

    // MARK: - Scroll offset persistence

    /// Scroll offsets keyed by scroll view ID (persists across frames).
    private var scrollOffsets: [Int: Int] = [:]

    /// Counter for scroll view ID assignment (reset each frame).
    private var nextScrollId: Int = 0

    /// Row positions of focused controls (rebuilt each frame).
    private var focusPositions: [Int: Int] = [:]  // focusId → row

    public init() {}

    /// Call at the start of each render frame.
    public func beginFrame() {
        ring.removeAll()
        nextId = 0
        nextScrollId = 0
        focusPositions.removeAll()
    }

    /// Register a focusable view and return its ID.
    public func register() -> Int {
        let id = nextId
        nextId += 1
        ring.append(id)
        return id
    }

    /// Record the row position of a focused control (for auto-scroll).
    public func setFocusPosition(_ focusId: Int, row: Int) {
        focusPositions[focusId] = row
    }

    /// Whether the given ID is currently focused.
    public func isFocused(_ id: Int?) -> Bool {
        guard let id, !ring.isEmpty else { return false }
        let clampedIndex = focusedIndex % ring.count
        return ring[clampedIndex] == id
    }

    /// The currently focused ID, if any.
    public var focusedId: Int? {
        guard !ring.isEmpty else { return nil }
        return ring[focusedIndex % ring.count]
    }

    /// The row position of the currently focused control, if known.
    public var focusedRow: Int? {
        guard let fid = focusedId else { return nil }
        return focusPositions[fid]
    }

    /// Move focus to the next item in the ring.
    public func focusNext() {
        guard !ring.isEmpty else { return }
        focusedIndex = (focusedIndex + 1) % ring.count
        RenderFlag.needsRender = true
    }

    /// Move focus to the previous item in the ring.
    public func focusPrevious() {
        guard !ring.isEmpty else { return }
        focusedIndex = (focusedIndex - 1 + ring.count) % ring.count
        RenderFlag.needsRender = true
    }

    /// Whether any focusable views are registered.
    public var hasFocusableViews: Bool {
        !ring.isEmpty
    }

    // MARK: - Scroll View Support

    /// Register a scroll view and return its ID.
    public func registerScrollView() -> Int {
        let id = nextScrollId
        nextScrollId += 1
        return id
    }

    /// Get the scroll offset for a scroll view.
    public func scrollOffset(for id: Int) -> Int {
        scrollOffsets[id] ?? 0
    }

    /// Set the scroll offset for a scroll view.
    public func setScrollOffset(_ offset: Int, for id: Int) {
        scrollOffsets[id] = offset
    }
}
