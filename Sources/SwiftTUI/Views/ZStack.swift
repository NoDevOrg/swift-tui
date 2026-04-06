/// A view that overlays its children on top of each other.
public struct ZStack<Content: View>: View {
    public typealias Body = Never

    let content: Content
    let alignment: Alignment

    public init(
        alignment: Alignment = .center,
        @ViewBuilder content: () -> Content
    ) {
        self.alignment = alignment
        self.content = content()
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        let children = resolveChildren()
        var maxWidth = 0
        var maxHeight = 0
        for child in children {
            let size = child.sizeThatFits(proposal)
            maxWidth = max(maxWidth, size.width)
            maxHeight = max(maxHeight, size.height)
        }
        return Size2D(width: maxWidth, height: maxHeight)
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let children = resolveChildren()
        let proposal = SizeProposal(width: region.width, height: region.height)

        for child in children {
            let size = child.sizeThatFits(proposal)
            let xOffset = alignH(childWidth: size.width, containerWidth: region.width)
            let yOffset = alignV(childHeight: size.height, containerHeight: region.height)
            let childRegion = Region(
                row: region.row + yOffset,
                col: region.col + xOffset,
                width: size.width,
                height: size.height
            )
            child.render(into: &buffer, region: childRegion, context: context)
        }
    }

    private func resolveChildren() -> [AnyView] {
        if let group = content as? any ViewGroup {
            return group.children
        }
        return [AnyView(content)]
    }

    private func alignH(childWidth: Int, containerWidth: Int) -> Int {
        switch alignment.horizontal {
        case .leading: 0
        case .center: max(0, (containerWidth - childWidth) / 2)
        case .trailing: max(0, containerWidth - childWidth)
        }
    }

    private func alignV(childHeight: Int, containerHeight: Int) -> Int {
        switch alignment.vertical {
        case .top: 0
        case .center: max(0, (containerHeight - childHeight) / 2)
        case .bottom: max(0, containerHeight - childHeight)
        }
    }
}
