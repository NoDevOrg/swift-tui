/// Modifier that sets the background color for all child views.
struct _BackgroundColorModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let color: Color

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        content.sizeThatFits(proposal)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        // Fill the region with background color first
        let bgCell = Cell(character: " ", style: Style(background: color))
        buffer.fill(region: region, cell: bgCell)

        var ctx = context
        ctx.style.background = color
        content.render(into: &buffer, region: region, context: ctx)
    }
}

extension View {
    /// Sets the background color for this view's region.
    public func backgroundColor(_ color: Color) -> some View {
        _BackgroundColorModifier(content: self, color: color)
    }
}
