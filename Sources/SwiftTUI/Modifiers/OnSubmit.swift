/// Modifier that registers a handler for the Enter key.
struct _OnSubmitModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let action: () -> Void

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        content.sizeThatFits(proposal)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let capturedAction = action
        context.keyHandlerStore?.register { key in
            if key == .enter {
                capturedAction()
            }
        }
        content.render(into: &buffer, region: region, context: context)
    }
}

extension View {
    /// Registers a handler that is called when Enter is pressed.
    public func onSubmit(_ action: @escaping () -> Void) -> some View {
        _OnSubmitModifier(content: self, action: action)
    }
}
