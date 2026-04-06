import Testing
@testable import SwiftTUI

@Suite("DisplayWidth Tests")
struct DisplayWidthTests {
    @Test func asciiIsWidth1() {
        #expect(DisplayWidth.of("A" as Character) == 1)
        #expect(DisplayWidth.of(" " as Character) == 1)
        #expect(DisplayWidth.of("z" as Character) == 1)
    }

    @Test func cjkIsWidth2() {
        #expect(DisplayWidth.of("\u{4F60}" as Character) == 2)  // 你
        #expect(DisplayWidth.of("\u{4E16}" as Character) == 2)  // 世
    }

    @Test func fullwidthIsWidth2() {
        #expect(DisplayWidth.of("\u{FF21}" as Character) == 2)  // Ａ (fullwidth A)
    }

    @Test func stringWidth() {
        #expect(DisplayWidth.of("Hello") == 5)
        #expect(DisplayWidth.of("\u{4F60}\u{597D}") == 4)  // 你好 = 4 columns
        #expect(DisplayWidth.of("A\u{4F60}B") == 4)  // A + 你(2) + B = 4
    }

    @Test func emptyStringIsZero() {
        #expect(DisplayWidth.of("") == 0)
    }
}
