import Testing
@testable import SwiftTUI

@Suite("StackLayout Tests")
struct StackLayoutTests {
    @Test func verticalStackSizesCorrectly() {
        let vstack = VStack(spacing: 0) {
            Text("Hello")  // 5 wide, 1 tall
            Text("World")  // 5 wide, 1 tall
        }
        let size = vstack.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 5)
        #expect(size.height == 2)
    }

    @Test func verticalStackWithSpacing() {
        let vstack = VStack(spacing: 1) {
            Text("A")
            Text("B")
            Text("C")
        }
        let size = vstack.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.height == 5) // 3 lines + 2 spacings
    }

    @Test func horizontalStackSizes() {
        let hstack = HStack(spacing: 1) {
            Text("Hi")   // 2 wide
            Text("Bye")  // 3 wide
        }
        let size = hstack.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 6) // 2 + 1 + 3
        #expect(size.height == 1)
    }

    @Test func spacerExpandsInVStack() {
        let vstack = VStack(spacing: 0) {
            Text("Top")
            Spacer()
            Text("Bottom")
        }
        let size = vstack.sizeThatFits(SizeProposal(width: 20, height: 10))
        // Spacer should expand to fill: 10 - 1 - 1 = 8
        #expect(size.height == 10)
    }

    @Test func spacerExpandsInHStack() {
        let hstack = HStack(spacing: 0) {
            Text("L")
            Spacer()
            Text("R")
        }
        let size = hstack.sizeThatFits(SizeProposal(width: 20, height: 5))
        #expect(size.width == 20)
    }

    @Test func verticalStackRendersChildren() {
        var buffer = Buffer(width: 10, height: 5)
        let vstack = VStack(spacing: 0) {
            Text("AAA")
            Text("BBB")
        }
        let region = Region(row: 0, col: 0, width: 10, height: 5)
        vstack.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "A")
        #expect(buffer[0, 1].character == "B")
    }

    @Test func horizontalStackRendersChildren() {
        var buffer = Buffer(width: 10, height: 5)
        let hstack = HStack(spacing: 1) {
            Text("A")
            Text("B")
        }
        let region = Region(row: 0, col: 0, width: 10, height: 5)
        hstack.render(into: &buffer, region: region, context: RenderContext())
        // HStack center-aligns vertically: (5 - 1) / 2 = row 2
        #expect(buffer[0, 2].character == "A")
        #expect(buffer[2, 2].character == "B") // col 0 + 1 char + 1 spacing = col 2
    }

    @Test func dividerFillsWidth() {
        var buffer = Buffer(width: 10, height: 1)
        let divider = Divider()
        let region = Region(row: 0, col: 0, width: 10, height: 1)
        divider.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "─")
        #expect(buffer[9, 0].character == "─")
    }
}
