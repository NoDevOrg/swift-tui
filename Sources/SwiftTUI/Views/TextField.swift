/// A single-line text input field that accepts keyboard input when focused.
public struct TextField: View {
    public typealias Body = Never

    let placeholder: String
    let text: Binding<String>

    public init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self.text = text
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        let width = proposal.width ?? 20
        return Size2D(width: width, height: 1)
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        guard !context.isDisabled else {
            let style = Style(foreground: .brightBlack)
            renderField(into: &buffer, region: region, style: style, isFocused: false)
            return
        }

        let focusId = context.focusStore?.register()
        let isFocused = context.focusStore?.isFocused(focusId) ?? false

        let style = context.style
        renderField(into: &buffer, region: region, style: style, isFocused: isFocused)

        let capturedText = text
        context.keyHandlerStore?.register { key in
            guard context.focusStore?.isFocused(focusId) ?? false else { return }
            switch key {
            case .character(let ch):
                capturedText.wrappedValue.append(ch)
            case .backspace:
                if !capturedText.wrappedValue.isEmpty {
                    capturedText.wrappedValue.removeLast()
                }
            default:
                break
            }
        }
    }

    private func renderField(into buffer: inout Buffer, region: Region, style: Style, isFocused: Bool) {
        let fieldWidth = region.width
        guard fieldWidth >= 2 else { return }
        let innerWidth = fieldWidth - 2  // space for [ and ]

        let content = text.wrappedValue
        let displayText: String
        var textStyle = style

        if content.isEmpty && !isFocused {
            displayText = placeholder
            textStyle.foreground = textStyle.foreground ?? .brightBlack
            textStyle.dim = true
        } else {
            displayText = content
        }

        // Truncate or pad to inner width
        let displayWidth = DisplayWidth.of(displayText)
        let shown: String
        if displayWidth > innerWidth {
            // Show the tail of the text
            var width = 0
            var start = displayText.endIndex
            for idx in displayText.indices.reversed() {
                let charWidth = DisplayWidth.of(displayText[idx])
                if width + charWidth > innerWidth { break }
                width += charWidth
                start = idx
            }
            shown = String(displayText[start...])
        } else {
            shown = displayText
        }

        // Draw brackets
        buffer[region.col, region.row] = Cell(character: "[", style: style)
        buffer[region.col + fieldWidth - 1, region.row] = Cell(character: "]", style: style)

        // Fill inner area
        for col in (region.col + 1) ..< (region.col + fieldWidth - 1) {
            buffer[col, region.row] = Cell(character: " ", style: textStyle)
        }

        // Write text content
        if !shown.isEmpty {
            buffer.write(x: region.col + 1, y: region.row, string: shown, style: textStyle)
        }

        // Cursor indicator when focused
        if isFocused {
            let cursorCol = region.col + 1 + min(DisplayWidth.of(shown), innerWidth - 1)
            if cursorCol < region.col + fieldWidth - 1 {
                buffer[cursorCol, region.row] = Cell(
                    character: "_",
                    style: Style(foreground: style.foreground, underline: true)
                )
            }
        }
    }
}
