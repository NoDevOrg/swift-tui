import Testing
@testable import SwiftTUI

@Suite("ScrollView Tests")
struct ScrollViewTests {
    @Test func scrollViewFillsProposedSize() {
        let sv = ScrollView {
            Text("Hello")
        }
        let size = sv.sizeThatFits(SizeProposal(width: 30, height: 10))
        #expect(size.width == 30)
        #expect(size.height == 10)
    }

    @Test func scrollViewRendersVisibleContent() {
        var buffer = Buffer(width: 15, height: 3)
        let sv = ScrollView {
            Text("Line 1")
            Text("Line 2")
            Text("Line 3")
        }
        let region = Region(row: 0, col: 0, width: 15, height: 3)
        sv.render(into: &buffer, region: region, context: RenderContext())
        // First three lines should be visible (viewport = 3 rows)
        #expect(buffer[0, 0].character == "L")
    }

    @Test func scrollViewWithFocusStore() {
        var buffer = Buffer(width: 20, height: 5)
        let focusStore = FocusStore()
        let sv = ScrollView {
            Text("Item 1")
            Text("Item 2")
        }
        let region = Region(row: 0, col: 0, width: 20, height: 5)
        let context = RenderContext(focusStore: focusStore)
        sv.render(into: &buffer, region: region, context: context)
        // Should render without crashing
        #expect(buffer[0, 0].character == "I")
    }
}
