/// A view that arranges its children vertically.
public struct VStack<Content: View>: View {
    public typealias Body = Never

    let content: Content
    let alignment: HorizontalAlignment
    let spacing: Int

    public init(
        alignment: HorizontalAlignment = .leading,
        spacing: Int = 0,
        @ViewBuilder content: () -> Content
    ) {
        self.alignment = alignment
        self.spacing = spacing
        self.content = content()
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        let children = resolveChildren()
        let layouts = StackLayout.layout(children: children, proposal: proposal, axis: .vertical, spacing: spacing)
        return StackLayout.totalSize(layouts: layouts, axis: .vertical, spacing: spacing)
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let children = resolveChildren()
        let proposal = SizeProposal(width: region.width, height: region.height)
        let layouts = StackLayout.layout(children: children, proposal: proposal, axis: .vertical, spacing: spacing)

        for (i, layout) in layouts.enumerated() {
            let crossOffset = alignCross(
                childSize: layout.size.width,
                containerSize: region.width,
                alignment: alignment
            )
            let childRegion = Region(
                row: region.row + layout.origin.y,
                col: region.col + crossOffset,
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

    private func alignCross(childSize: Int, containerSize: Int, alignment: HorizontalAlignment) -> Int {
        switch alignment {
        case .leading: 0
        case .center: max(0, (containerSize - childSize) / 2)
        case .trailing: max(0, containerSize - childSize)
        }
    }
}
