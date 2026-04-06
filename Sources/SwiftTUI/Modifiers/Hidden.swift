/// Modifier that hides a view while preserving its layout space.
struct _HiddenModifier<Content: View>: View {
    typealias Body = Never

    let content: Content

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        content.sizeThatFits(proposal)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        // Don't render — view is hidden but still occupies space
    }
}

extension View {
    /// Hides this view while preserving its layout space.
    public func hidden() -> some View {
        _HiddenModifier(content: self)
    }
}
