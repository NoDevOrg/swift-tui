/// Modifier that disables interaction for a view and its children.
struct _DisabledModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let isDisabled: Bool

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        content.sizeThatFits(proposal)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        var ctx = context
        if isDisabled {
            ctx.isDisabled = true
        }
        content.render(into: &buffer, region: region, context: ctx)
    }
}

extension View {
    /// Disables interaction for this view and its children.
    public func disabled(_ isDisabled: Bool = true) -> some View {
        _DisabledModifier(content: self, isDisabled: isDisabled)
    }
}
