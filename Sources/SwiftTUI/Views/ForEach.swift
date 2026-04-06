/// A view that generates children from a collection of data.
///
/// Conforms to ViewGroup so stacks can extract individual children for layout.
public struct ForEach<Data: RandomAccessCollection, ID: Hashable, Content: View>: View {
    public typealias Body = Never

    let data: Data
    let id: KeyPath<Data.Element, ID>
    let content: (Data.Element) -> Content

    /// Create a ForEach with an explicit ID key path.
    public init(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = data
        self.id = id
        self.content = content
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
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
        var row = region.row
        for child in children {
            let remaining = region.height - (row - region.row)
            guard remaining > 0 else { break }
            let proposal = SizeProposal(width: region.width, height: remaining)
            let size = child.sizeThatFits(proposal)
            let childRegion = Region(row: row, col: region.col, width: region.width, height: size.height)
            child.render(into: &buffer, region: childRegion, context: context)
            row += size.height
        }
    }
}

extension ForEach: ViewGroup {
    var children: [AnyView] {
        data.map { element in AnyView(content(element)) }
    }
}

// MARK: - Convenience initializers

extension ForEach where Data.Element: Identifiable, ID == Data.Element.ID {
    /// Create a ForEach from Identifiable elements.
    public init(_ data: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = data
        self.id = \.id
        self.content = content
    }
}

extension ForEach where Data == Range<Int>, ID == Int {
    /// Create a ForEach over an integer range.
    public init(_ range: Range<Int>, @ViewBuilder content: @escaping (Int) -> Content) {
        self.data = range
        self.id = \.self
        self.content = content
    }
}
