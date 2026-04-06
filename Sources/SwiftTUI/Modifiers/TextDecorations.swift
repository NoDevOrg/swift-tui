// MARK: - Bold

struct _BoldModifier<Content: View>: View {
    typealias Body = Never
    let content: Content

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D { content.sizeThatFits(proposal) }
    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        var ctx = context; ctx.style.bold = true
        content.render(into: &buffer, region: region, context: ctx)
    }
}

// MARK: - Dim

struct _DimModifier<Content: View>: View {
    typealias Body = Never
    let content: Content

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D { content.sizeThatFits(proposal) }
    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        var ctx = context; ctx.style.dim = true
        content.render(into: &buffer, region: region, context: ctx)
    }
}

// MARK: - Italic

struct _ItalicModifier<Content: View>: View {
    typealias Body = Never
    let content: Content

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D { content.sizeThatFits(proposal) }
    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        var ctx = context; ctx.style.italic = true
        content.render(into: &buffer, region: region, context: ctx)
    }
}

// MARK: - Underline

struct _UnderlineModifier<Content: View>: View {
    typealias Body = Never
    let content: Content

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D { content.sizeThatFits(proposal) }
    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        var ctx = context; ctx.style.underline = true
        content.render(into: &buffer, region: region, context: ctx)
    }
}

// MARK: - Strikethrough

struct _StrikethroughModifier<Content: View>: View {
    typealias Body = Never
    let content: Content

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D { content.sizeThatFits(proposal) }
    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        var ctx = context; ctx.style.strikethrough = true
        content.render(into: &buffer, region: region, context: ctx)
    }
}

// MARK: - Inverse

struct _InverseModifier<Content: View>: View {
    typealias Body = Never
    let content: Content

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D { content.sizeThatFits(proposal) }
    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        var ctx = context; ctx.style.inverse = true
        content.render(into: &buffer, region: region, context: ctx)
    }
}

// MARK: - View Extensions

extension View {
    public func bold() -> some View { _BoldModifier(content: self) }
    public func dim() -> some View { _DimModifier(content: self) }
    public func italic() -> some View { _ItalicModifier(content: self) }
    public func underline() -> some View { _UnderlineModifier(content: self) }
    public func strikethrough() -> some View { _StrikethroughModifier(content: self) }
    public func inverse() -> some View { _InverseModifier(content: self) }
}
