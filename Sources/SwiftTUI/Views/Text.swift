/// A view that displays one or more lines of text.
public struct Text: View {
    public typealias Body = Never

    let content: String
    let style: Style

    public init(_ content: String, style: Style = .plain) {
        self.content = content
        self.style = style
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        let lines = layoutLines(maxWidth: proposal.width)
        let maxLineWidth = lines.map { DisplayWidth.of($0) }.max() ?? 0
        return Size2D(width: maxLineWidth, height: lines.count)
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        let mergedStyle = mergeStyle(context.style)
        let lines = layoutLines(maxWidth: region.width)

        for (i, line) in lines.enumerated() {
            let row = region.row + i
            guard row < region.row + region.height else { break }
            buffer.write(x: region.col, y: row, string: line, style: mergedStyle)
        }
    }

    // MARK: - Text Layout

    /// Break content into lines that fit within maxWidth.
    private func layoutLines(maxWidth: Int?) -> [String] {
        guard !content.isEmpty else { return [""] }

        let maxW = maxWidth ?? Int.max

        // Split by explicit newlines first
        let paragraphs = content.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)

        var result: [String] = []
        for paragraph in paragraphs {
            if paragraph.isEmpty {
                result.append("")
                continue
            }

            let words = paragraph.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
            var currentLine = ""
            var currentWidth = 0

            for word in words {
                let wordWidth = DisplayWidth.of(word)

                if currentLine.isEmpty {
                    // First word on line — always take it (may truncate later)
                    if wordWidth <= maxW {
                        currentLine = word
                        currentWidth = wordWidth
                    } else {
                        // Word too long — truncate
                        currentLine = truncate(word, to: maxW)
                        currentWidth = maxW
                    }
                } else {
                    let spaceAndWord = 1 + wordWidth
                    if currentWidth + spaceAndWord <= maxW {
                        currentLine += " " + word
                        currentWidth += spaceAndWord
                    } else {
                        result.append(currentLine)
                        if wordWidth <= maxW {
                            currentLine = word
                            currentWidth = wordWidth
                        } else {
                            currentLine = truncate(word, to: maxW)
                            currentWidth = maxW
                        }
                    }
                }
            }
            result.append(currentLine)
        }

        return result
    }

    /// Truncate a string to fit within maxWidth columns, appending "…" if needed.
    private func truncate(_ string: String, to maxWidth: Int) -> String {
        guard maxWidth > 0 else { return "" }
        var width = 0
        var result = ""
        for char in string {
            let charWidth = DisplayWidth.of(char)
            if width + charWidth > maxWidth - 1 && width + charWidth > maxWidth {
                result += "…"
                return result
            }
            if width + charWidth > maxWidth {
                break
            }
            result.append(char)
            width += charWidth
        }
        return result
    }

    /// Merge inherited style with this text's explicit style.
    private func mergeStyle(_ inherited: Style) -> Style {
        var merged = style
        if merged.foreground == nil { merged.foreground = inherited.foreground }
        if merged.background == nil { merged.background = inherited.background }
        if !merged.bold { merged.bold = inherited.bold }
        if !merged.dim { merged.dim = inherited.dim }
        if !merged.italic { merged.italic = inherited.italic }
        if !merged.underline { merged.underline = inherited.underline }
        if !merged.inverse { merged.inverse = inherited.inverse }
        if !merged.strikethrough { merged.strikethrough = inherited.strikethrough }
        return merged
    }
}
