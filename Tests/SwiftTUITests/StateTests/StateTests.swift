import Testing
@testable import SwiftTUI

@Suite("State Tests")
struct StateTests {
    @Test func stateInitialValue() {
        let state = State(wrappedValue: 42)
        #expect(state.wrappedValue == 42)
    }

    @Test func stateMutation() {
        let state = State(wrappedValue: 0)
        RenderFlag.needsRender = false
        state.wrappedValue = 10
        #expect(state.wrappedValue == 10)
    }

    @Test func stateSetTriggersRenderFlag() {
        let state = State(wrappedValue: 0)
        RenderFlag.needsRender = false
        state.wrappedValue = 1
        #expect(RenderFlag.needsRender == true)
    }

    @Test func statePersistsThroughCopy() {
        let state = State(wrappedValue: 0)
        let copy = state
        state.wrappedValue = 99
        // Both share the same Box, so copy sees the new value
        #expect(copy.wrappedValue == 99)
    }

    @Test func bindingReadsState() {
        let state = State(wrappedValue: 5)
        let binding = state.projectedValue
        #expect(binding.wrappedValue == 5)
    }

    @Test func bindingWritesState() {
        let state = State(wrappedValue: 0)
        let binding = state.projectedValue
        RenderFlag.needsRender = false
        binding.wrappedValue = 42
        #expect(state.wrappedValue == 42)
        #expect(RenderFlag.needsRender == true)
    }

    @Test func constantBindingIgnoresSet() {
        let binding = Binding.constant(10)
        binding.wrappedValue = 99
        #expect(binding.wrappedValue == 10)
    }

    @Test func keyHandlerStoreDispatches() {
        let store = KeyHandlerStore()
        var received: KeyEvent?
        store.register { key in received = key }
        store.dispatch(.up)
        #expect(received == .up)
    }

    @Test func keyHandlerStoreClearsHandlers() {
        let store = KeyHandlerStore()
        store.register { _ in }
        #expect(store.hasHandlers == true)
        store.clear()
        #expect(store.hasHandlers == false)
    }
}
