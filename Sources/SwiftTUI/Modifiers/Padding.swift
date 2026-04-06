/// Edge insets for padding.
public struct EdgeInsets: Equatable, Sendable {
    public var top: Int
    public var leading: Int
    public var bottom: Int
    public var trailing: Int

    public init(top: Int = 0, leading: Int = 0, bottom: Int = 0, trailing: Int = 0) {
        self.top = top
        self.leading = leading
        self.bottom = bottom
        self.trailing = trailing
    }

    /// Uniform insets on all edges.
    public init(_ amount: Int) {
        self.top = amount
        self.leading = amount
        self.bottom = amount
        self.trailing = amount
    }

    var horizontalTotal: Int { leading + trailing }
    var verticalTotal: Int { top + bottom }
}

/// Modifier that adds space around a view's content.
struct _PaddingModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let insets: EdgeInsets

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        let innerProposal = SizeProposal(
            width: proposal.width.map { max(0, $0 - insets.horizontalTotal) },
            height: proposal.height.map { max(0, $0 - insets.verticalTotal) }
        )
        let innerSize = content.sizeThatFits(innerProposal)
        return Size2D(
            width: innerSize.width + insets.horizontalTotal,
            height: innerSize.height + insets.verticalTotal
        )
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let innerRegion = Region(
            row: region.row + insets.top,
            col: region.col + insets.leading,
            width: max(0, region.width - insets.horizontalTotal),
            height: max(0, region.height - insets.verticalTotal)
        )
        content.render(into: &buffer, region: innerRegion, context: context)
    }
}

extension View {
    /// Adds uniform padding on all edges.
    public func padding(_ amount: Int = 1) -> some View {
        _PaddingModifier(content: self, insets: EdgeInsets(amount))
    }

    /// Adds padding with specific edge insets.
    public func padding(_ insets: EdgeInsets) -> some View {
        _PaddingModifier(content: self, insets: insets)
    }
}
