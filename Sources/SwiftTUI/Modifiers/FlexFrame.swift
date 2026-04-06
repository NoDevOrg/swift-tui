/// Modifier that constrains a view's size within min/max bounds.
struct _FlexFrameModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let minWidth: Int?
    let maxWidth: Int?
    let minHeight: Int?
    let maxHeight: Int?
    let alignment: Alignment

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        let childSize = content.sizeThatFits(proposal)
        return Size2D(
            width: clamp(childSize.width, min: minWidth, max: maxWidth),
            height: clamp(childSize.height, min: minHeight, max: maxHeight)
        )
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let frameWidth = clamp(region.width, min: minWidth, max: maxWidth)
        let frameHeight = clamp(region.height, min: minHeight, max: maxHeight)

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

    private func clamp(_ value: Int, min minVal: Int?, max maxVal: Int?) -> Int {
        var result = value
        if let lo = minVal { result = max(result, lo) }
        if let hi = maxVal { result = min(result, hi) }
        return result
    }
}

extension View {
    /// Constrains this view's size within flexible min/max bounds.
    public func flexFrame(
        minWidth: Int? = nil,
        maxWidth: Int? = nil,
        minHeight: Int? = nil,
        maxHeight: Int? = nil,
        alignment: Alignment = .center
    ) -> some View {
        _FlexFrameModifier(
            content: self,
            minWidth: minWidth, maxWidth: maxWidth,
            minHeight: minHeight, maxHeight: maxHeight,
            alignment: alignment
        )
    }
}
