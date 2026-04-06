/// Double-buffered terminal screen that emits only changed cells.
public struct Screen: Sendable {
    /// The buffer being drawn into (back buffer).
    public var back: Buffer
    /// What's currently displayed (front buffer).
    private var front: Buffer

    public var width: Int { back.width }
    public var height: Int { back.height }

    public init(width: Int, height: Int) {
        self.back = Buffer(width: width, height: height)
        self.front = Buffer(width: width, height: height)
    }

    /// Compare back vs front buffer, emit ANSI sequences for changed cells.
    /// After flush, the front buffer is updated to match back.
    public mutating func flush() -> String {
        var output = ""
        var currentStyle = Style.plain
        var lastRow = -1
        var lastCol = -1

        for row in 0 ..< height {
            for col in 0 ..< width {
                let backCell = back[col, row]
                let frontCell = front[col, row]

                guard backCell != frontCell else { continue }

                // Move cursor if not at expected position
                if row != lastRow || col != lastCol {
                    output += "\u{1B}[\(row + 1);\(col + 1)H"
                }

                // Apply style diff
                let diff = backCell.style.ansiDiff(from: currentStyle)
                if !diff.isEmpty {
                    output += diff
                    currentStyle = backCell.style
                }

                if !backCell.isContinuation {
                    output += String(backCell.character)
                }

                lastRow = row
                lastCol = col + 1  // cursor advances after write
            }
        }

        // Reset style at end
        if currentStyle != .plain {
            output += "\u{1B}[0m"
        }

        // Swap: front = back
        front = back

        return output
    }

    /// Resize both buffers. Clears content.
    public mutating func resize(width: Int, height: Int) {
        self.back = Buffer(width: width, height: height)
        self.front = Buffer(width: width, height: height)
    }

    /// Force a full redraw on next flush by clearing the front buffer
    /// while keeping back buffer content intact.
    public mutating func invalidate() {
        front = Buffer(width: width, height: height, fill: Cell(character: "\0"))
    }
}
