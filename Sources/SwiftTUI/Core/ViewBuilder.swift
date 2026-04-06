/// Result builder for composing views declaratively.
@resultBuilder
public struct ViewBuilder {
    // Empty block → EmptyView
    public static func buildBlock() -> EmptyView {
        EmptyView()
    }

    // Single view → pass through
    public static func buildBlock<Content: View>(_ content: Content) -> Content {
        content
    }

    // Multiple views → TupleView with parameter packs
    public static func buildBlock<each V: View>(_ views: repeat each V) -> TupleView<repeat each V> {
        TupleView(repeat each views)
    }

    // if/else → ConditionalView
    public static func buildEither<TrueContent: View, FalseContent: View>(
        first: TrueContent
    ) -> ConditionalView<TrueContent, FalseContent> {
        .trueContent(first)
    }

    public static func buildEither<TrueContent: View, FalseContent: View>(
        second: FalseContent
    ) -> ConditionalView<TrueContent, FalseContent> {
        .falseContent(second)
    }

    // if (without else) → OptionalView
    public static func buildOptional<Content: View>(_ content: Content?) -> OptionalView<Content> {
        OptionalView(content)
    }

    // Expression passthrough
    public static func buildExpression<Content: View>(_ expression: Content) -> Content {
        expression
    }
}
