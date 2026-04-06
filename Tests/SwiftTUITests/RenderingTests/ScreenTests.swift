import Testing
@testable import SwiftTUI

@Suite("Screen Tests")
struct ScreenTests {
    @Test func flushEmitsChangedCells() {
        var screen = Screen(width: 5, height: 1)
        screen.back.write(x: 0, y: 0, string: "Hi")
        let output = screen.flush()
        // Should contain cursor move and the characters
        #expect(output.contains("H"))
        #expect(output.contains("i"))
    }

    @Test func secondFlushWithNoChangesEmitsNothing() {
        var screen = Screen(width: 5, height: 1)
        screen.back.write(x: 0, y: 0, string: "Hi")
        _ = screen.flush()
        // Write the same content again
        screen.back.write(x: 0, y: 0, string: "Hi")
        let output = screen.flush()
        #expect(output == "")
    }

    @Test func flushEmitsDiffOnly() {
        var screen = Screen(width: 5, height: 1)
        screen.back.write(x: 0, y: 0, string: "Hello")
        _ = screen.flush()

        screen.back.write(x: 0, y: 0, string: "Hallo")
        let output = screen.flush()
        // Should contain 'a' (changed cell) but not need to re-emit 'H'
        #expect(output.contains("a"))
    }

    @Test func invalidateForcesFullRedraw() {
        var screen = Screen(width: 3, height: 1)
        screen.back.write(x: 0, y: 0, string: "ABC")
        _ = screen.flush()
        screen.invalidate()
        // Same content, but invalidated — should emit everything
        screen.back.write(x: 0, y: 0, string: "ABC")
        let output = screen.flush()
        #expect(output.contains("A"))
        #expect(output.contains("B"))
        #expect(output.contains("C"))
    }

    @Test func resizeClearsBuffers() {
        var screen = Screen(width: 3, height: 1)
        screen.back.write(x: 0, y: 0, string: "Hi")
        _ = screen.flush()
        screen.resize(width: 5, height: 2)
        #expect(screen.width == 5)
        #expect(screen.height == 2)
    }

    @Test func resizeThenRenderUseNewDimensions() {
        // Simulate: render centered text, resize smaller, re-render
        // Text should be positioned based on new dimensions
        let text = "Hello"

        // Initial: 40 wide, 10 tall
        var screen = Screen(width: 40, height: 10)
        let x1 = (screen.width - text.count) / 2  // 17
        let y1 = screen.height / 2                  // 5
        screen.back.write(x: x1, y: y1, string: text)
        _ = screen.flush()

        // Resize to 20 wide, 6 tall
        screen.resize(width: 20, height: 6)
        screen.back.clear()
        let x2 = (screen.width - text.count) / 2  // 7
        let y2 = screen.height / 2                  // 3
        screen.back.write(x: x2, y: y2, string: text)
        let output = screen.flush()

        // Text must appear at new centered position (row 4, col 8 in 1-indexed)
        #expect(x2 == 7)
        #expect(y2 == 3)
        #expect(x2 != x1)
        #expect(y2 != y1)
        // Flush should emit content at the new position
        #expect(output.contains("Hello"))
        #expect(output.contains("\u{1B}[\(y2 + 1);\(x2 + 1)H"))
    }

    @Test func resizeFlushEmitsAllCells() {
        // After resize, front and back are both fresh — any written content should flush
        var screen = Screen(width: 10, height: 1)
        screen.back.write(x: 0, y: 0, string: "Before")
        _ = screen.flush()

        screen.resize(width: 5, height: 1)
        screen.back.write(x: 0, y: 0, string: "After")
        let output = screen.flush()
        // All 5 chars should be emitted since front buffer is blank after resize
        #expect(output.contains("A"))
        #expect(output.contains("f"))
        #expect(output.contains("t"))
        #expect(output.contains("e"))
        #expect(output.contains("r"))
    }
}
