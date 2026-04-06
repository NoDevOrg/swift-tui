import Testing
@testable import SwiftTUI

@Suite("Style ANSI Tests")
struct StyleTests {
    @Test func plainStyleEmitsReset() {
        let style = Style.plain
        #expect(style.ansiSequence == "\u{1B}[0m")
    }

    @Test func boldGreenForeground() {
        let style = Style(foreground: .green, bold: true)
        let seq = style.ansiSequence
        #expect(seq.contains("1"))   // bold
        #expect(seq.contains("32"))  // green fg
    }

    @Test func rgbColor() {
        let style = Style(foreground: .rgb(255, 128, 0))
        let seq = style.ansiSequence
        #expect(seq.contains("38;2;255;128;0"))
    }

    @Test func paletteColor() {
        let style = Style(foreground: .palette(42))
        let seq = style.ansiSequence
        #expect(seq.contains("38;5;42"))
    }

    @Test func diffIdenticalStylesReturnsEmpty() {
        let style = Style(foreground: .red, bold: true)
        #expect(style.ansiDiff(from: style) == "")
    }

    @Test func diffAddingBoldEmitsOnly1() {
        let before = Style(foreground: .red)
        let after = Style(foreground: .red, bold: true)
        let diff = after.ansiDiff(from: before)
        #expect(diff.contains("1"))
        #expect(!diff.contains("31"))  // foreground didn't change
    }

    @Test func diffRemovingBoldEmitsReset() {
        let before = Style(foreground: .red, bold: true)
        let after = Style(foreground: .red)
        let diff = after.ansiDiff(from: before)
        #expect(diff.contains("0"))  // reset needed
    }

    @Test func backgroundCode() {
        let style = Style(background: .blue)
        let seq = style.ansiSequence
        #expect(seq.contains("44"))
    }

    @Test func allAttributes() {
        let style = Style(
            foreground: .white,
            background: .black,
            bold: true,
            dim: true,
            italic: true,
            underline: true,
            inverse: true,
            strikethrough: true
        )
        let seq = style.ansiSequence
        #expect(seq.contains("1"))  // bold
        #expect(seq.contains("2"))  // dim
        #expect(seq.contains("3"))  // italic
        #expect(seq.contains("4"))  // underline
        #expect(seq.contains("7"))  // inverse
        #expect(seq.contains("9"))  // strikethrough
    }
}
