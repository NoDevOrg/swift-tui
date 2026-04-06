/// Modifier that sets an environment value for a view's subtree.
struct _EnvironmentModifier<Content: View, Value>: View {
    typealias Body = Never

    let content: Content
    let keyPath: WritableKeyPath<EnvironmentValues, Value>
    let value: Value

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        content.sizeThatFits(proposal)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        var ctx = context
        ctx.environmentValues[keyPath: keyPath] = value

        let previous = RenderEnvironment.current
        RenderEnvironment.current = ctx.environmentValues
        content.render(into: &buffer, region: region, context: ctx)
        RenderEnvironment.current = previous
    }
}

extension View {
    /// Sets an environment value for this view's subtree.
    public func environment<V>(
        _ keyPath: WritableKeyPath<EnvironmentValues, V>,
        _ value: V
    ) -> some View {
        _EnvironmentModifier(content: self, keyPath: keyPath, value: value)
    }
}
