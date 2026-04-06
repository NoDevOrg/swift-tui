import Testing
@testable import SwiftTUI

@Suite("Padding Tests")
struct PaddingTests {
    @Test func uniformPaddingAddsToSize() {
        let view = Text("Hi").padding(2)
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        // "Hi" = 2 wide, 1 tall. Padding 2 on each side = 2+4=6 wide, 1+4=5 tall
        #expect(size.width == 6)
        #expect(size.height == 5)
    }

    @Test func asymmetricPadding() {
        let insets = EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
        let view = Text("X").padding(insets)
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 20))
        #expect(size.width == 1 + 2 + 4) // char + leading + trailing
        #expect(size.height == 1 + 1 + 3) // char + top + bottom
    }

    @Test func paddingInsetsChildRegion() {
        var buffer = Buffer(width: 10, height: 5)
        let view = Text("AB").padding(1)
        let region = Region(row: 0, col: 0, width: 10, height: 5)
        view.render(into: &buffer, region: region, context: RenderContext())
        // With padding 1, text starts at row 1, col 1
        #expect(buffer[0, 0] == .blank)
        #expect(buffer[1, 1].character == "A")
        #expect(buffer[2, 1].character == "B")
    }

    @Test func zeroPaddingNoChange() {
        let view = Text("Hi").padding(0)
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 2)
        #expect(size.height == 1)
    }
}
