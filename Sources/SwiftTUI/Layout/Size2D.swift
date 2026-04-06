/// A concrete size with width and height, returned by views during layout.
public struct Size2D: Equatable, Sendable {
    public var width: Int
    public var height: Int

    public init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }

    public static let zero = Size2D(width: 0, height: 0)
}
