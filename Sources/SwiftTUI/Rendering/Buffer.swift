/// A flat row-major grid of `Cell` values representing terminal content.
public struct Buffer: Equatable, Sendable {
    public let width: Int
    public let height: Int
    public private(set) var cells: [Cell]

    public init(width: Int, height: Int, fill: Cell = .blank) {
        self.width = width
        self.height = height
        self.cells = Array(repeating: fill, count: width * height)
    }

    /// Access a cell at (x, y). x is column, y is row. Origin is top-left.
    public subscript(x: Int, y: Int) -> Cell {
        get {
            precondition(inBounds(x: x, y: y), "Buffer subscript out of bounds: (\(x), \(y))")
            return cells[y * width + x]
        }
        set {
            precondition(inBounds(x: x, y: y), "Buffer subscript out of bounds: (\(x), \(y))")
            cells[y * width + x] = newValue
        }
    }

    /// Write a string at (x, y) with the given style, handling wide characters.
    /// Characters that extend beyond the buffer width are clipped.
    public mutating func write(x: Int, y: Int, string: String, style: Style = .plain) {
        guard inBounds(x: 0, y: y) else { return }

        var col = x
        for char in string {
            guard col < width else { break }
            guard col >= 0 else {
                col += DisplayWidth.of(char)
                continue
            }

            let charWidth = DisplayWidth.of(char)
            self[col, y] = Cell(character: char, style: style)

            if charWidth == 2 {
                let next = col + 1
                if next < width {
                    self[next, y] = Cell(character: " ", style: style, isContinuation: true)
                }
            }
            col += charWidth
        }
    }

    /// Fill an entire region with a single cell value.
    public mutating func fill(region: Region, cell: Cell = .blank) {
        let clipped = region.clipped(to: Region(row: 0, col: 0, width: width, height: height))
        for row in clipped.row ..< clipped.row + clipped.height {
            for col in clipped.col ..< clipped.col + clipped.width {
                self[col, row] = cell
            }
        }
    }

    /// Clear the entire buffer to blank cells.
    public mutating func clear() {
        cells = Array(repeating: .blank, count: width * height)
    }

    private func inBounds(x: Int, y: Int) -> Bool {
        x >= 0 && x < width && y >= 0 && y < height
    }
}
