/// A type that represents a piece of terminal UI.
///
/// Views either compose other views via `body`, or are primitive views
/// that implement `sizeThatFits` and `render` directly.
public protocol View {
    associatedtype Body: View
    @ViewBuilder var body: Body { get }

    /// Returns the size this view needs given a proposal from its parent.
    func sizeThatFits(_ proposal: SizeProposal) -> Size2D

    /// Renders this view into the buffer within the given region.
    func render(into buffer: inout Buffer, region: Region, context: RenderContext)
}

// Default implementations: delegate to body.
extension View {
    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        body.sizeThatFits(proposal)
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        body.render(into: &buffer, region: region, context: context)
    }
}

// Primitive views have Body == Never and must override sizeThatFits/render.
extension View where Body == Never {
    public var body: Never {
        fatalError("Primitive views must not access body")
    }
}

// Never as a View terminates the type recursion.
extension Never: View {
    public typealias Body = Never
    public var body: Never { fatalError() }
    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D { fatalError() }
    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) { fatalError() }
}
