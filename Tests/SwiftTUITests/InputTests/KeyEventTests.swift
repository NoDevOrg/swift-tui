import Testing
@testable import SwiftTUI

@Suite("KeyEvent Tests")
struct KeyEventTests {
    @Test func parseArrowUp() {
        let event = KeyReader.parse([0x1B, 0x5B, 0x41])
        #expect(event == .up)
    }

    @Test func parseArrowDown() {
        let event = KeyReader.parse([0x1B, 0x5B, 0x42])
        #expect(event == .down)
    }

    @Test func parseArrowRight() {
        let event = KeyReader.parse([0x1B, 0x5B, 0x43])
        #expect(event == .right)
    }

    @Test func parseArrowLeft() {
        let event = KeyReader.parse([0x1B, 0x5B, 0x44])
        #expect(event == .left)
    }

    @Test func parseEnter() {
        #expect(KeyReader.parse([0x0D]) == .enter)
        #expect(KeyReader.parse([0x0A]) == .enter)
    }

    @Test func parseTab() {
        #expect(KeyReader.parse([0x09]) == .tab)
    }

    @Test func parseBackspace() {
        #expect(KeyReader.parse([0x7F]) == .backspace)
        #expect(KeyReader.parse([0x08]) == .backspace)
    }

    @Test func parseRegularCharacter() {
        #expect(KeyReader.parse([0x61]) == .character("a"))
        #expect(KeyReader.parse([0x41]) == .character("A"))
        #expect(KeyReader.parse([0x20]) == .character(" "))
    }

    @Test func parseCtrlC() {
        #expect(KeyReader.parse([0x03]) == .ctrl("c"))
    }

    @Test func parseCtrlA() {
        #expect(KeyReader.parse([0x01]) == .ctrl("a"))
    }

    @Test func parseDelete() {
        let event = KeyReader.parse([0x1B, 0x5B, 0x33, 0x7E])
        #expect(event == .delete)
    }

    @Test func parsePageUp() {
        let event = KeyReader.parse([0x1B, 0x5B, 0x35, 0x7E])
        #expect(event == .pageUp)
    }

    @Test func parsePageDown() {
        let event = KeyReader.parse([0x1B, 0x5B, 0x36, 0x7E])
        #expect(event == .pageDown)
    }

    @Test func parseHome() {
        #expect(KeyReader.parse([0x1B, 0x5B, 0x48]) == .home)
    }

    @Test func parseEnd() {
        #expect(KeyReader.parse([0x1B, 0x5B, 0x46]) == .end)
    }

    @Test func parseSS3ArrowUp() {
        let event = KeyReader.parse([0x1B, 0x4F, 0x41])
        #expect(event == .up)
    }

    @Test func parseStandaloneEscape() {
        let event = KeyReader.parse([0x1B])
        #expect(event == .escape)
    }

    @Test func parseEmptyReturnsNil() {
        let event = KeyReader.parse([])
        #expect(event == nil)
    }
}
