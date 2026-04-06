/// Modifier that constrains a view to a fixed width and/or height.
struct _FrameModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let fixedWidth: Int?
    let fixedHeight: Int?
    let alignment: Alignment

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        let childProposal = SizeProposal(
            width: fixedWidth ?? proposal.width,
            height: fixedHeight ?? proposal.height
        )
        let childSize = content.sizeThatFits(childProposal)
        return Size2D(
            width: fixedWidth ?? childSize.width,
            height: fixedHeight ?? childSize.height
        )
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let frameWidth = fixedWidth ?? region.width
        let frameHeight = fixedHeight ?? region.height

        let childProposal = SizeProposal(width: frameWidth, height: frameHeight)
        let childSize = content.sizeThatFits(childProposal)

        let xOffset: Int = switch alignment.horizontal {
        case .leading: 0
        case .center: max(0, (frameWidth - childSize.width) / 2)
        case .trailing: max(0, frameWidth - childSize.width)
        }

        let yOffset: Int = switch alignment.vertical {
        case .top: 0
        case .center: max(0, (frameHeight - childSize.height) / 2)
        case .bottom: max(0, frameHeight - childSize.height)
        }

        let childRegion = Region(
            row: region.row + yOffset,
            col: region.col + xOffset,
            width: min(childSize.width, frameWidth),
            height: min(childSize.height, frameHeight)
        )
        content.render(into: &buffer, region: childRegion, context: context)
    }
}

extension View {
    /// Constrains this view to a fixed width and/or height.
    public func frame(
        width: Int? = nil,
        height: Int? = nil,
        alignment: Alignment = .center
    ) -> some View {
        _FrameModifier(content: self, fixedWidth: width, fixedHeight: height, alignment: alignment)
    }
}
