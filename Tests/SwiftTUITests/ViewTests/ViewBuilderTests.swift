import Testing
@testable import SwiftTUI

@Suite("ViewBuilder Tests")
struct ViewBuilderTests {
    @Test func emptyBuilderProducesEmptyView() {
        @ViewBuilder var view: some View {
            // empty
        }
        let size = view.sizeThatFits(SizeProposal(width: 10, height: 10))
        #expect(size == .zero)
    }

    @Test func singleViewPassesThrough() {
        @ViewBuilder var view: some View {
            Text("Hi")
        }
        let size = view.sizeThatFits(SizeProposal(width: 10, height: 10))
        #expect(size.width == 2)
        #expect(size.height == 1)
    }

    @Test func multipleViewsCreatesTupleView() {
        @ViewBuilder var view: some View {
            Text("A")
            Text("B")
        }
        // TupleView lays out vertically by default
        let size = view.sizeThatFits(SizeProposal(width: 10, height: 10))
        #expect(size.height == 2)
    }

    @Test func conditionalViewIfElse() {
        let flag = true
        @ViewBuilder var view: some View {
            if flag {
                Text("True")
            } else {
                Text("False!")
            }
        }
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 4) // "True"
    }

    @Test func optionalViewNil() {
        let show = false
        @ViewBuilder var view: some View {
            if show {
                Text("Hidden")
            }
        }
        let size = view.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size == .zero)
    }

    @Test func customViewComposition() {
        struct MyView: View {
            var body: some View {
                VStack(spacing: 0) {
                    Text("Title")
                    Text("Body text here")
                }
            }
        }
        let view = MyView()
        let size = view.sizeThatFits(SizeProposal(width: 80, height: 24))
        #expect(size.width == 14) // "Body text here"
        #expect(size.height == 2)
    }
}
