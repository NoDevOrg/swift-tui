/// A view that shows one of two alternatives, produced by `if/else` in ViewBuilder.
public enum ConditionalView<TrueContent: View, FalseContent: View>: View {
    case trueContent(TrueContent)
    case falseContent(FalseContent)

    public typealias Body = Never

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        switch self {
        case .trueContent(let view): view.sizeThatFits(proposal)
        case .falseContent(let view): view.sizeThatFits(proposal)
        }
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        switch self {
        case .trueContent(let view): view.render(into: &buffer, region: region, context: context)
        case .falseContent(let view): view.render(into: &buffer, region: region, context: context)
        }
    }
}
