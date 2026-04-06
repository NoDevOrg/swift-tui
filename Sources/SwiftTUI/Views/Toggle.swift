/// A checkbox toggle that switches on Space/Enter when focused.
public struct Toggle: View {
    public typealias Body = Never

    let label: String
    let isOn: Binding<Bool>

    public init(_ label: String, isOn: Binding<Bool>) {
        self.label = label
        self.isOn = isOn
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        Size2D(width: DisplayWidth.of(label) + 4, height: 1)  // "[x] label"
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        guard !context.isDisabled else {
            let style = Style(foreground: .brightBlack)
            let check = isOn.wrappedValue ? "x" : " "
            buffer.write(x: region.col, y: region.row, string: "[\(check)] \(label)", style: style)
            return
        }

        let focusId = context.focusStore?.register()
        let isFocused = context.focusStore?.isFocused(focusId) ?? false

        let check = isOn.wrappedValue ? "x" : " "
        let checkboxStyle: Style
        if isFocused {
            checkboxStyle = Style(foreground: context.style.foreground, inverse: true)
        } else {
            checkboxStyle = context.style
        }

        // Render checkbox with focus highlight
        buffer.write(x: region.col, y: region.row, string: "[\(check)]", style: checkboxStyle)
        // Render label normally
        buffer.write(x: region.col + 4, y: region.row, string: label, style: context.style)

        let capturedIsOn = isOn
        context.keyHandlerStore?.register { key in
            guard context.focusStore?.isFocused(focusId) ?? false else { return }
            if key == .character(" ") || key == .enter {
                capturedIsOn.wrappedValue.toggle()
            }
        }
    }
}
