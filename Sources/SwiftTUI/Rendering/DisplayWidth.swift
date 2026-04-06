/// Unicode display width utilities for terminal rendering.
public enum DisplayWidth {
    /// Returns the number of terminal columns a character occupies (1 or 2).
    public static func of(_ char: Character) -> Int {
        let scalar = char.unicodeScalars.first!
        return isWide(scalar) ? 2 : 1
    }

    /// Returns the display width of a string in terminal columns.
    public static func of(_ string: String) -> Int {
        var width = 0
        for char in string {
            width += of(char)
        }
        return width
    }

    /// Whether a Unicode scalar is a wide (2-cell) character.
    private static func isWide(_ scalar: Unicode.Scalar) -> Bool {
        let v = scalar.value

        // CJK Unified Ideographs
        if (0x4E00...0x9FFF).contains(v) { return true }
        // CJK Unified Ideographs Extension A
        if (0x3400...0x4DBF).contains(v) { return true }
        // CJK Unified Ideographs Extension B
        if (0x20000...0x2A6DF).contains(v) { return true }
        // CJK Compatibility Ideographs
        if (0xF900...0xFAFF).contains(v) { return true }
        // CJK Compatibility Ideographs Supplement
        if (0x2F800...0x2FA1F).contains(v) { return true }
        // Hangul Syllables
        if (0xAC00...0xD7AF).contains(v) { return true }
        // Fullwidth Forms
        if (0xFF01...0xFF60).contains(v) { return true }
        if (0xFFE0...0xFFE6).contains(v) { return true }
        // CJK Radicals / Kangxi
        if (0x2E80...0x2FDF).contains(v) { return true }
        // CJK Symbols and Punctuation
        if (0x3000...0x303E).contains(v) { return true }
        // Hiragana, Katakana
        if (0x3040...0x30FF).contains(v) { return true }
        // Bopomofo
        if (0x3100...0x312F).contains(v) { return true }
        // Enclosed CJK Letters
        if (0x3200...0x32FF).contains(v) { return true }
        // CJK Compatibility
        if (0x3300...0x33FF).contains(v) { return true }
        // Yi Syllables / Radicals
        if (0xA000...0xA4CF).contains(v) { return true }
        // Emoji modifiers and regional indicators are often wide
        if (0x1F300...0x1F9FF).contains(v) { return true }
        if (0x1FA00...0x1FA6F).contains(v) { return true }
        if (0x1FA70...0x1FAFF).contains(v) { return true }
        // Miscellaneous Symbols and Pictographs
        if (0x1F600...0x1F64F).contains(v) { return true }

        return false
    }
}
