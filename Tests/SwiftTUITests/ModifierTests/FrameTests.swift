import Testing
@testable import SwiftTUI

@Suite("Frame Tests")
struct FrameTests {
    @Test func fixedWidthConstrainsSize() {
        let view = Text("Hello World").frame(width: 5)
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 5)
    }

    @Test func fixedHeightConstrainsSize() {
        let view = Text("Hi").frame(height: 3)
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.height == 3)
    }

    @Test func frameCentersChildByDefault() {
        var buffer = Buffer(width: 10, height: 3)
        let view = Text("Hi").frame(width: 10, height: 3)
        let region = Region(row: 0, col: 0, width: 10, height: 3)
        view.render(into: &buffer, region: region, context: RenderContext())
        // "Hi" (2 wide) centered in 10 = col 4
        // 1 tall centered in 3 = row 1
        #expect(buffer[4, 1].character == "H")
        #expect(buffer[5, 1].character == "i")
    }

    @Test func frameTopLeadingAlignment() {
        var buffer = Buffer(width: 10, height: 3)
        let view = Text("Hi").frame(width: 10, height: 3, alignment: .topLeading)
        let region = Region(row: 0, col: 0, width: 10, height: 3)
        view.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "H")
        #expect(buffer[1, 0].character == "i")
    }

    @Test func frameBottomTrailingAlignment() {
        var buffer = Buffer(width: 10, height: 3)
        let view = Text("Hi").frame(width: 10, height: 3, alignment: .bottomTrailing)
        let region = Region(row: 0, col: 0, width: 10, height: 3)
        view.render(into: &buffer, region: region, context: RenderContext())
        // "Hi" (2 wide) trailing in 10 = col 8, bottom in 3 = row 2
        #expect(buffer[8, 2].character == "H")
        #expect(buffer[9, 2].character == "i")
    }

    @Test func flexFrameMinWidth() {
        let view = Text("Hi").flexFrame(minWidth: 10)
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 10)
    }

    @Test func flexFrameMaxWidth() {
        let view = Spacer().flexFrame(maxWidth: 5)
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 5)
    }

    @Test func modifierComposition() {
        // padding + border + frame should compose correctly
        let view = Text("Hi")
            .padding(1)
            .border(.rounded)

        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        // "Hi" = 2×1, +padding 1 each side = 4×3, +border 1 each side = 6×5
        #expect(size.width == 6)
        #expect(size.height == 5)
    }
}
