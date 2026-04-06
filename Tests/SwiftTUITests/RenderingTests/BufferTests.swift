import Testing
@testable import SwiftTUI

@Suite("Buffer Tests")
struct BufferTests {
    @Test func initializesWithBlankCells() {
        let buf = Buffer(width: 3, height: 2)
        for y in 0..<2 {
            for x in 0..<3 {
                #expect(buf[x, y] == .blank)
            }
        }
    }

    @Test func writeStringAtPosition() {
        var buf = Buffer(width: 10, height: 1)
        buf.write(x: 2, y: 0, string: "Hi")
        #expect(buf[2, 0].character == "H")
        #expect(buf[3, 0].character == "i")
        #expect(buf[0, 0] == .blank)
        #expect(buf[4, 0] == .blank)
    }

    @Test func writeStringWithStyle() {
        var buf = Buffer(width: 10, height: 1)
        let style = Style(foreground: .red, bold: true)
        buf.write(x: 0, y: 0, string: "AB", style: style)
        #expect(buf[0, 0].style == style)
        #expect(buf[1, 0].style == style)
    }

    @Test func writeClipsAtRightEdge() {
        var buf = Buffer(width: 3, height: 1)
        buf.write(x: 1, y: 0, string: "ABCDE")
        #expect(buf[1, 0].character == "A")
        #expect(buf[2, 0].character == "B")
        // Only 2 chars fit (columns 1 and 2)
    }

    @Test func writeWideCharacter() {
        var buf = Buffer(width: 5, height: 1)
        buf.write(x: 0, y: 0, string: "\u{4F60}")  // 你 (CJK, width 2)
        #expect(buf[0, 0].character == "\u{4F60}")
        #expect(buf[0, 0].isContinuation == false)
        #expect(buf[1, 0].isContinuation == true)
    }

    @Test func fillRegion() {
        var buf = Buffer(width: 4, height: 3)
        let cell = Cell(character: "#", style: Style(foreground: .blue))
        buf.fill(region: Region(row: 1, col: 1, width: 2, height: 1), cell: cell)
        #expect(buf[1, 1].character == "#")
        #expect(buf[2, 1].character == "#")
        #expect(buf[0, 1] == .blank)
        #expect(buf[3, 1] == .blank)
    }

    @Test func clear() {
        var buf = Buffer(width: 3, height: 1)
        buf.write(x: 0, y: 0, string: "ABC")
        buf.clear()
        #expect(buf[0, 0] == .blank)
        #expect(buf[1, 0] == .blank)
        #expect(buf[2, 0] == .blank)
    }
}
