/// A rectangular area in the terminal grid, used for layout and clipping.
public struct Region: Equatable, Sendable {
    public var row: Int
    public var col: Int
    public var width: Int
    public var height: Int

    public init(row: Int, col: Int, width: Int, height: Int) {
        self.row = row
        self.col = col
        self.width = width
        self.height = height
    }

    /// Returns the intersection of this region with another, clamped to valid bounds.
    public func clipped(to bounds: Region) -> Region {
        let minRow = max(row, bounds.row)
        let minCol = max(col, bounds.col)
        let maxRow = min(row + height, bounds.row + bounds.height)
        let maxCol = min(col + width, bounds.col + bounds.width)

        return Region(
            row: minRow,
            col: minCol,
            width: max(0, maxCol - minCol),
            height: max(0, maxRow - minRow)
        )
    }
}
