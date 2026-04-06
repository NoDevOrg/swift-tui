/// Modifier that calls an action the first time a view is rendered.
struct _OnAppearModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let action: () -> Void
    private let hasFired: Box

    private final class Box: @unchecked Sendable {
        var value = false
    }

    init(content: Content, action: @escaping () -> Void) {
        self.content = content
        self.action = action
        self.hasFired = Box()
    }

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        content.sizeThatFits(proposal)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        if !hasFired.value {
            hasFired.value = true
            action()
        }
        content.render(into: &buffer, region: region, context: context)
    }
}

extension View {
    /// Performs an action the first time this view appears.
    public func onAppear(perform action: @escaping () -> Void) -> some View {
        _OnAppearModifier(content: self, action: action)
    }
}
