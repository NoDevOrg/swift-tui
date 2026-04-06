/// An interactive button that activates on Enter/Space when focused.
public struct Button: View {
    public typealias Body = Never

    let label: String
    let action: () -> Void

    public init(_ label: String, action: @escaping () -> Void) {
        self.label = label
        self.action = action
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        Size2D(width: DisplayWidth.of(label) + 4, height: 1)  // "[ label ]"
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        guard !context.isDisabled else {
            let style = Style(foreground: .brightBlack)
            buffer.write(x: region.col, y: region.row, string: "[ \(label) ]", style: style)
            return
        }

        let focusId = context.focusStore?.register()
        let isFocused = context.focusStore?.isFocused(focusId) ?? false

        var style = context.style
        if isFocused {
            style.inverse = true
        }

        buffer.write(x: region.col, y: region.row, string: "[ \(label) ]", style: style)

        let capturedAction = action
        context.keyHandlerStore?.register { key in
            guard context.focusStore?.isFocused(focusId) ?? false else { return }
            if key == .enter || key == .character(" ") {
                capturedAction()
            }
        }
    }
}
