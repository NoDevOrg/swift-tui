/// Modifier that sets the foreground color for all child views.
struct _ForegroundColorModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let color: Color

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        content.sizeThatFits(proposal)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        var ctx = context
        ctx.style.foreground = color
        content.render(into: &buffer, region: region, context: ctx)
    }
}

extension View {
    /// Sets the foreground color for this view and its children.
    public func foregroundColor(_ color: Color) -> some View {
        _ForegroundColorModifier(content: self, color: color)
    }
}
