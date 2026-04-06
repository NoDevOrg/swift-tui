/// A single cell in the terminal buffer.
public struct Cell: Equatable, Sendable {
    /// The character displayed in this cell.
    public var character: Character

    /// Visual style (colors, attributes).
    public var style: Style

    /// Whether this cell is a continuation of a wide character in the preceding cell.
    public var isContinuation: Bool

    public init(
        character: Character = " ",
        style: Style = .plain,
        isContinuation: Bool = false
    ) {
        self.character = character
        self.style = style
        self.isContinuation = isContinuation
    }

    /// A blank cell with default style.
    public static let blank = Cell()
}
