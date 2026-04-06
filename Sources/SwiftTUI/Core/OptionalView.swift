/// A view that wraps optional content, produced by `if` (without `else`) in ViewBuilder.
public struct OptionalView<Content: View>: View {
    public typealias Body = Never

    let content: Content?

    public init(_ content: Content?) {
        self.content = content
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        content?.sizeThatFits(proposal) ?? .zero
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        content?.render(into: &buffer, region: region, context: context)
    }
}
