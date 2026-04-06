import Testing
@testable import SwiftTUI

@Suite("Control Tests")
struct ControlTests {
    @Test func buttonSizeThatFits() {
        let button = Button("OK") {}
        let size = button.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 6)  // "[ OK ]"
        #expect(size.height == 1)
    }

    @Test func buttonRendersLabel() {
        var buffer = Buffer(width: 10, height: 1)
        let button = Button("Hi") {}
        let region = Region(row: 0, col: 0, width: 10, height: 1)
        button.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "[")
        #expect(buffer[2, 0].character == "H")
        #expect(buffer[3, 0].character == "i")
        #expect(buffer[5, 0].character == "]")
    }

    @Test func toggleSizeThatFits() {
        let toggle = Toggle("Agree", isOn: .constant(false))
        let size = toggle.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(size.width == 9)  // "[x] Agree"
        #expect(size.height == 1)
    }

    @Test func toggleRendersChecked() {
        var buffer = Buffer(width: 15, height: 1)
        let toggle = Toggle("On", isOn: .constant(true))
        let region = Region(row: 0, col: 0, width: 15, height: 1)
        toggle.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "[")
        #expect(buffer[1, 0].character == "x")
        #expect(buffer[2, 0].character == "]")
    }

    @Test func toggleRendersUnchecked() {
        var buffer = Buffer(width: 15, height: 1)
        let toggle = Toggle("Off", isOn: .constant(false))
        let region = Region(row: 0, col: 0, width: 15, height: 1)
        toggle.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[1, 0].character == " ")
    }

    @Test func textFieldSizeThatFits() {
        let tf = TextField("Name", text: .constant(""))
        let size = tf.sizeThatFits(SizeProposal(width: 15, height: 5))
        #expect(size.width == 15)
        #expect(size.height == 1)
    }

    @Test func textFieldRendersPlaceholderWhenEmpty() {
        var buffer = Buffer(width: 20, height: 1)
        let tf = TextField("Name", text: .constant(""))
        let region = Region(row: 0, col: 0, width: 20, height: 1)
        tf.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].character == "[")
        #expect(buffer[1, 0].character == "N")  // placeholder
        #expect(buffer[19, 0].character == "]")
    }

    @Test func textFieldRendersContent() {
        var buffer = Buffer(width: 20, height: 1)
        let tf = TextField("Name", text: .constant("Alice"))
        let region = Region(row: 0, col: 0, width: 20, height: 1)
        tf.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[1, 0].character == "A")
        #expect(buffer[2, 0].character == "l")
    }

    @Test func disabledControlNotFocusable() {
        let store = FocusStore()
        var buffer = Buffer(width: 20, height: 1)
        let button = Button("OK") {}
        let region = Region(row: 0, col: 0, width: 20, height: 1)
        let context = RenderContext(focusStore: store, isDisabled: true)
        button.render(into: &buffer, region: region, context: context)
        // Disabled control should not register with focus store
        #expect(store.hasFocusableViews == false)
    }
}
