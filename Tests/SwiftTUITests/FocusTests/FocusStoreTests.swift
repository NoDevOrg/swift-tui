import Testing
@testable import SwiftTUI

@Suite("FocusStore Tests")
struct FocusStoreTests {
    @Test func registerAssignsSequentialIds() {
        let store = FocusStore()
        let id0 = store.register()
        let id1 = store.register()
        let id2 = store.register()
        #expect(id0 == 0)
        #expect(id1 == 1)
        #expect(id2 == 2)
    }

    @Test func firstRegisteredIsFocusedByDefault() {
        let store = FocusStore()
        let id0 = store.register()
        _ = store.register()
        #expect(store.isFocused(id0) == true)
    }

    @Test func focusNextCycles() {
        RenderFlag.needsRender = false
        let store = FocusStore()
        let id0 = store.register()
        let id1 = store.register()
        let id2 = store.register()

        #expect(store.isFocused(id0) == true)
        store.focusNext()
        #expect(store.isFocused(id1) == true)
        store.focusNext()
        #expect(store.isFocused(id2) == true)
        store.focusNext()
        #expect(store.isFocused(id0) == true)  // wraps around
    }

    @Test func focusPreviousCycles() {
        RenderFlag.needsRender = false
        let store = FocusStore()
        let id0 = store.register()
        _ = store.register()
        let id2 = store.register()

        #expect(store.isFocused(id0) == true)
        store.focusPrevious()
        #expect(store.isFocused(id2) == true)  // wraps to end
    }

    @Test func focusNextSetsNeedsRender() {
        let store = FocusStore()
        _ = store.register()
        _ = store.register()
        RenderFlag.needsRender = false
        store.focusNext()
        #expect(RenderFlag.needsRender == true)
    }

    @Test func beginFrameClearsRingButPreservesIndex() {
        let store = FocusStore()
        _ = store.register()
        _ = store.register()
        _ = store.register()
        RenderFlag.needsRender = false
        store.focusNext()  // index = 1

        store.beginFrame()
        // Re-register same number of items
        _ = store.register()
        let id1 = store.register()
        _ = store.register()
        // Focus should still be at index 1
        #expect(store.isFocused(id1) == true)
    }

    @Test func isFocusedReturnsFalseForNil() {
        let store = FocusStore()
        _ = store.register()
        #expect(store.isFocused(nil) == false)
    }

    @Test func hasFocusableViews() {
        let store = FocusStore()
        #expect(store.hasFocusableViews == false)
        _ = store.register()
        #expect(store.hasFocusableViews == true)
    }

    @Test func parseShiftTab() {
        let event = KeyReader.parse([0x1B, 0x5B, 0x5A])
        #expect(event == .shiftTab)
    }
}
