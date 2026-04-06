/// A vertically scrolling container that clips content to its region.
///
/// Scroll offset persists across frames via FocusStore. Auto-scrolls to keep
/// the focused item visible. Draws a scroll indicator on the right edge.
public struct ScrollView<Content: View>: View {
    public typealias Body = Never

    let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        // ScrollView fills available space
        Size2D(
            width: proposal.width ?? 40,
            height: proposal.height ?? 10
        )
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let children = resolveChildren()
        guard !children.isEmpty, region.height > 0, region.width > 0 else { return }

        let scrollId = context.focusStore?.registerScrollView() ?? 0
        var scrollOffset = context.focusStore?.scrollOffset(for: scrollId) ?? 0

        // Size all children to compute total content height
        let contentWidth = region.width - 1  // Reserve 1 col for scroll indicator
        var childLayouts: [(view: AnyView, size: Size2D, rowStart: Int)] = []
        var totalHeight = 0

        for child in children {
            let proposal = SizeProposal(width: contentWidth, height: nil)
            let size = child.sizeThatFits(proposal)
            childLayouts.append((view: child, size: size, rowStart: totalHeight))
            totalHeight += size.height
        }

        // Clamp scroll offset
        let maxOffset = max(0, totalHeight - region.height)
        scrollOffset = max(0, min(scrollOffset, maxOffset))

        // Render visible children
        for (child, size, rowStart) in childLayouts {
            let childEnd = rowStart + size.height
            let viewportEnd = scrollOffset + region.height

            // Skip if entirely outside viewport
            if childEnd <= scrollOffset || rowStart >= viewportEnd {
                // Still need to let controls register with focus store
                // Render into a throwaway region (zero height)
                let dummyRegion = Region(row: region.row, col: region.col, width: contentWidth, height: 0)
                child.render(into: &buffer, region: dummyRegion, context: context)
                continue
            }

            // Compute visible portion
            let visibleRow = region.row + (rowStart - scrollOffset)
            let childRegion = Region(
                row: visibleRow,
                col: region.col,
                width: contentWidth,
                height: size.height
            )

            // Clip to viewport
            let clipped = childRegion.clipped(to: Region(
                row: region.row,
                col: region.col,
                width: contentWidth,
                height: region.height
            ))

            if clipped.height > 0 {
                child.render(into: &buffer, region: clipped, context: context)
            }
        }

        // After rendering children, check if focused item needs auto-scroll
        if let focusStore = context.focusStore,
           focusStore.focusedId != nil {
            // Find the child that contains the focused control
            // We approximate by checking focus positions
            for (_, _, rowStart) in childLayouts {
                let rowEnd = rowStart + 1  // Each focusable is ~1 row
                if rowStart < scrollOffset {
                    // Focused item is above viewport
                    scrollOffset = rowStart
                    focusStore.setScrollOffset(scrollOffset, for: scrollId)
                    RenderFlag.needsRender = true
                    break
                } else if rowEnd > scrollOffset + region.height {
                    // Focused item is below viewport
                    scrollOffset = rowEnd - region.height
                    focusStore.setScrollOffset(scrollOffset, for: scrollId)
                    RenderFlag.needsRender = true
                    break
                }
            }
        }

        // Draw scroll indicator
        if totalHeight > region.height {
            drawScrollIndicator(
                into: &buffer,
                region: region,
                offset: scrollOffset,
                totalHeight: totalHeight,
                style: context.style
            )
        }

        // Register key handler for manual scrolling
        context.keyHandlerStore?.register { [scrollId] key in
            guard let focusStore = context.focusStore else { return }
            var offset = focusStore.scrollOffset(for: scrollId)
            switch key {
            case .pageUp:
                offset = max(0, offset - region.height)
                focusStore.setScrollOffset(offset, for: scrollId)
                RenderFlag.needsRender = true
            case .pageDown:
                offset = min(maxOffset, offset + region.height)
                focusStore.setScrollOffset(offset, for: scrollId)
                RenderFlag.needsRender = true
            default:
                break
            }
        }

        // Persist offset
        context.focusStore?.setScrollOffset(scrollOffset, for: scrollId)
    }

    private func resolveChildren() -> [AnyView] {
        if let group = content as? any ViewGroup {
            return group.children
        }
        return [AnyView(content)]
    }

    private func drawScrollIndicator(
        into buffer: inout Buffer,
        region: Region,
        offset: Int,
        totalHeight: Int,
        style: Style
    ) {
        let indicatorCol = region.col + region.width - 1
        let viewportRatio = Double(region.height) / Double(totalHeight)
        let indicatorHeight = max(1, Int(Double(region.height) * viewportRatio))
        let scrollRatio = totalHeight > region.height
            ? Double(offset) / Double(totalHeight - region.height)
            : 0.0
        let indicatorStart = Int(Double(region.height - indicatorHeight) * scrollRatio)

        let dimStyle = Style(foreground: .brightBlack)
        for row in 0 ..< region.height {
            let absRow = region.row + row
            if row >= indicatorStart && row < indicatorStart + indicatorHeight {
                buffer[indicatorCol, absRow] = Cell(character: "▐", style: style)
            } else {
                buffer[indicatorCol, absRow] = Cell(character: "│", style: dimStyle)
            }
        }
    }
}
