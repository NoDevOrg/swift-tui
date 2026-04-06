extension Style {
    /// Full SGR escape sequence to set this style from a reset state.
    public var ansiSequence: String {
        var codes: [String] = []

        if bold { codes.append("1") }
        if dim { codes.append("2") }
        if italic { codes.append("3") }
        if underline { codes.append("4") }
        if inverse { codes.append("7") }
        if strikethrough { codes.append("9") }

        if let fg = foreground, fg != .default {
            codes.append(fg.foregroundCode)
        }
        if let bg = background, bg != .default {
            codes.append(bg.backgroundCode)
        }

        if codes.isEmpty {
            return "\u{1B}[0m"
        }
        return "\u{1B}[\(codes.joined(separator: ";"))m"
    }

    /// Differential SGR sequence: only emit codes that changed from `previous`.
    /// Returns empty string if styles are identical.
    public func ansiDiff(from previous: Style) -> String {
        if self == previous { return "" }

        // If any attribute was turned off, we must reset and re-apply everything,
        // because SGR doesn't have individual "off" codes for all attributes reliably.
        let needsReset =
            (previous.bold && !bold) ||
            (previous.dim && !dim) ||
            (previous.italic && !italic) ||
            (previous.underline && !underline) ||
            (previous.inverse && !inverse) ||
            (previous.strikethrough && !strikethrough)

        if needsReset {
            return "\u{1B}[0m" + (self == .plain ? "" : ansiSequence)
        }

        var codes: [String] = []

        if bold && !previous.bold { codes.append("1") }
        if dim && !previous.dim { codes.append("2") }
        if italic && !previous.italic { codes.append("3") }
        if underline && !previous.underline { codes.append("4") }
        if inverse && !previous.inverse { codes.append("7") }
        if strikethrough && !previous.strikethrough { codes.append("9") }

        if foreground != previous.foreground {
            codes.append((foreground ?? .default).foregroundCode)
        }
        if background != previous.background {
            codes.append((background ?? .default).backgroundCode)
        }

        if codes.isEmpty { return "" }
        return "\u{1B}[\(codes.joined(separator: ";"))m"
    }
}
