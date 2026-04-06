/// A view that displays nothing and occupies no space.
public struct EmptyView: View {
    public typealias Body = Never

    public init() {}

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        .zero
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        // Nothing to render
    }
}
