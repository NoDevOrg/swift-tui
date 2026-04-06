import Testing
@testable import SwiftTUI

@Suite("Text Tests")
struct TextTests {
    @Test func singleLineSize() {
        let text = Text("Hello")
        let size = text.sizeThatFits(SizeProposal(width: 80, height: 24))
        #expect(size.width == 5)
        #expect(size.height == 1)
    }

    @Test func emptyTextSize() {
        let text = Text("")
        let size = text.sizeThatFits(SizeProposal(width: 80, height: 24))
        #expect(size.width == 0)
        #expect(size.height == 1)
    }

    @Test func wordWrapping() {
        let text = Text("Hello World Foo")
        // Width 11 fits "Hello World" but not "Hello World Foo"
        let size = text.sizeThatFits(SizeProposal(width: 11, height: 24))
        #expect(size.height == 2) // "Hello World" + "Foo"
    }

    @Test func rendersIntoBuffer() {
        var buffer = Buffer(width: 20, height: 3)
        let text = Text("Hi", style: Style(foreground: .red))
        let region = Region(row: 1, col: 2, width: 10, height: 1)
        text.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[2, 1].character == "H")
        #expect(buffer[3, 1].character == "i")
        #expect(buffer[2, 1].style.foreground == .red)
    }

    @Test func multilineExplicitNewlines() {
        let text = Text("Line 1\nLine 2\nLine 3")
        let size = text.sizeThatFits(SizeProposal(width: 80, height: 24))
        #expect(size.height == 3)
        #expect(size.width == 6) // "Line 1" is the widest
    }
}
