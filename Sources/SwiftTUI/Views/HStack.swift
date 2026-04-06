/// A view that arranges its children horizontally.
public struct HStack<Content: View>: View {
    public typealias Body = Never

    let content: Content
    let alignment: VerticalAlignment
    let spacing: Int

    public init(
        alignment: VerticalAlignment = .center,
        spacing: Int = 1,
        @ViewBuilder content: () -> Content
    ) {
        self.alignment = alignment
        self.spacing = spacing
        self.content = content()
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        let children = resolveChildren()
        let layouts = StackLayout.layout(children: children, proposal: proposal, axis: .horizontal, spacing: spacing)
        return StackLayout.totalSize(layouts: layouts, axis: .horizontal, spacing: spacing)
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let children = resolveChildren()
        let proposal = SizeProposal(width: region.width, height: region.height)
        let layouts = StackLayout.layout(children: children, proposal: proposal, axis: .horizontal, spacing: spacing)

        for (i, layout) in layouts.enumerated() {
            let crossOffset = alignCross(
                childSize: layout.size.height,
                containerSize: region.height,
                alignment: alignment
            )
            let childRegion = Region(
                row: region.row + crossOffset,
                col: region.col + layout.origin.x,
                width: layout.size.width,
                height: layout.size.height
            )
            children[i].render(into: &buffer, region: childRegion, context: context)
        }
    }

    private func resolveChildren() -> [AnyView] {
        if let group = content as? any ViewGroup {
            return group.children
        }
        return [AnyView(content)]
    }

    private func alignCross(childSize: Int, containerSize: Int, alignment: VerticalAlignment) -> Int {
        switch alignment {
        case .top: 0
        case .center: max(0, (containerSize - childSize) / 2)
        case .bottom: max(0, containerSize - childSize)
        }
    }
}
