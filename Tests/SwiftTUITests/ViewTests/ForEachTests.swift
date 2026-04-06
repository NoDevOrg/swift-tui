import Testing
@testable import SwiftTUI

@Suite("ForEach Tests")
struct ForEachTests {
    @Test func forEachProducesCorrectChildCount() {
        let items = ["A", "B", "C"]
        let forEach = ForEach(items, id: \.self) { item in
            Text(item)
        }
        let kids = forEach.children
        #expect(kids.count == 3)
    }

    @Test func forEachWithRangeWorks() {
        let forEach = ForEach(0..<5) { i in
            Text("Item \(i)")
        }
        let kids = forEach.children
        #expect(kids.count == 5)
    }

    @Test func forEachEmptyCollection() {
        let items: [String] = []
        let forEach = ForEach(items, id: \.self) { item in
            Text(item)
        }
        let kids = forEach.children
        #expect(kids.count == 0)
        let size = forEach.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size == .zero)
    }

    @Test func forEachSizeSumsChildren() {
        let forEach = ForEach(0..<3) { _ in
            Text("Hi")  // Each: width 2, height 1
        }
        let size = forEach.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 2)
        #expect(size.height == 3)
    }

    @Test func forEachRendersInVStack() {
        var buffer = Buffer(width: 10, height: 5)
        let vstack = VStack(spacing: 0) {
            ForEach(["A", "B", "C"], id: \.self) { item in
                Text(item)
            }
        }
        let region = Region(row: 0, col: 0, width: 10, height: 5)
        vstack.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "A")
        #expect(buffer[0, 1].character == "B")
        #expect(buffer[0, 2].character == "C")
    }

    @Test func forEachWithIdentifiable() {
        struct Item: Identifiable {
            let id: Int
            let name: String
        }
        let items = [Item(id: 1, name: "One"), Item(id: 2, name: "Two")]
        let forEach = ForEach(items) { item in
            Text(item.name)
        }
        #expect(forEach.children.count == 2)
    }
}
