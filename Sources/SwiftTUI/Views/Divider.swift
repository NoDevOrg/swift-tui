/// A visual separator line that fills the available width (in VStack) or height (in HStack).
public struct Divider: View {
    public typealias Body = Never

    public init() {}

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        // In a VStack: full width, 1 row tall
        // In an HStack: 1 col wide, full height
        // Default to horizontal divider (full width, 1 tall)
        Size2D(
            width: proposal.width ?? 1,
            height: 1
        )
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let style = context.style
        let char: Character = "─"
        for col in region.col ..< region.col + region.width {
            guard col < buffer.width else { break }
            buffer[col, region.row] = Cell(character: char, style: style)
        }
    }
}
