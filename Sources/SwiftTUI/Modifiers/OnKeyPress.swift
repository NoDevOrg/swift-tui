/// Modifier that registers a key event handler for a view.
struct _OnKeyPressModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let handler: (KeyEvent) -> Void

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        content.sizeThatFits(proposal)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        context.keyHandlerStore?.register(handler)
        content.render(into: &buffer, region: region, context: context)
    }
}

extension View {
    /// Registers a handler that is called when a key event occurs.
    public func onKeyPress(_ handler: @escaping (KeyEvent) -> Void) -> some View {
        _OnKeyPressModifier(content: self, handler: handler)
    }
}
