import Testing
@testable import SwiftTUI

@Suite("Border Tests")
struct BorderTests {
    @Test func borderAddsToSize() {
        let view = Text("Hi").border(.single)
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        // "Hi" = 2 wide, 1 tall + 2 for border = 4 wide, 3 tall
        #expect(size.width == 4)
        #expect(size.height == 3)
    }

    @Test func singleBorderCharacters() {
        var buffer = Buffer(width: 6, height: 3)
        let view = Text("Hi").border(.single)
        let region = Region(row: 0, col: 0, width: 6, height: 3)
        view.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "┌")
        #expect(buffer[5, 0].character == "┐")
        #expect(buffer[0, 2].character == "└")
        #expect(buffer[5, 2].character == "┘")
        #expect(buffer[1, 0].character == "─")
        #expect(buffer[0, 1].character == "│")
    }

    @Test func roundedBorderCorners() {
        var buffer = Buffer(width: 6, height: 3)
        let view = Text("Hi").border(.rounded)
        let region = Region(row: 0, col: 0, width: 6, height: 3)
        view.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "╭")
        #expect(buffer[5, 0].character == "╮")
        #expect(buffer[0, 2].character == "╰")
        #expect(buffer[5, 2].character == "╯")
    }

    @Test func borderContentInside() {
        var buffer = Buffer(width: 6, height: 3)
        let view = Text("Hi").border(.single)
        let region = Region(row: 0, col: 0, width: 6, height: 3)
        view.render(into: &buffer, region: region, context: RenderContext())
        // Content at row 1, col 1
        #expect(buffer[1, 1].character == "H")
        #expect(buffer[2, 1].character == "i")
    }

    @Test func doubleBorderCharacters() {
        var buffer = Buffer(width: 5, height: 3)
        let view = Text("X").border(.double)
        let region = Region(row: 0, col: 0, width: 5, height: 3)
        view.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "╔")
        #expect(buffer[1, 0].character == "═")
        #expect(buffer[0, 1].character == "║")
    }
}
