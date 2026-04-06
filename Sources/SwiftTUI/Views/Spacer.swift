/// A flexible space that expands to fill available space along the stack's main axis.
public struct Spacer: View {
    public typealias Body = Never

    let minLength: Int

    public init(minLength: Int = 0) {
        self.minLength = minLength
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        Size2D(
            width: max(minLength, proposal.width ?? minLength),
            height: max(minLength, proposal.height ?? minLength)
        )
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        // Spacer renders nothing visible
    }
}
