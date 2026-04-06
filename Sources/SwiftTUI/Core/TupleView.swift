/// A container view holding a variadic number of child views, produced by ViewBuilder.
public struct TupleView<each V: View>: View {
    public typealias Body = Never

    public let values: (repeat each V)

    public init(_ values: repeat each V) {
        self.values = (repeat each values)
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        // When used directly (not inside a stack), lay out vertically like an implicit VStack
        let kids = children
        guard !kids.isEmpty else { return .zero }

        var totalHeight = 0
        var maxWidth = 0
        for child in kids {
            let size = child.sizeThatFits(proposal)
            totalHeight += size.height
            maxWidth = max(maxWidth, size.width)
        }
        return Size2D(width: maxWidth, height: totalHeight)
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        // When rendered directly, stack children vertically
        var row = region.row
        for child in children {
            let proposal = SizeProposal(width: region.width, height: region.height - (row - region.row))
            let size = child.sizeThatFits(proposal)
            let childRegion = Region(row: row, col: region.col, width: region.width, height: size.height)
            child.render(into: &buffer, region: childRegion, context: context)
            row += size.height
        }
    }
}

extension TupleView: ViewGroup {
    var children: [AnyView] {
        var result: [AnyView] = []
        repeat result.append(AnyView(each values))
        return result
    }
}
