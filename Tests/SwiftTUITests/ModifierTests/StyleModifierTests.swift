import Testing
@testable import SwiftTUI

@Suite("Style Modifier Tests")
struct StyleModifierTests {
    @Test func foregroundColorPropagates() {
        var buffer = Buffer(width: 10, height: 1)
        let view = Text("Hi").foregroundColor(.red)
        let region = Region(row: 0, col: 0, width: 10, height: 1)
        view.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].style.foreground == .red)
    }

    @Test func boldPropagates() {
        var buffer = Buffer(width: 10, height: 1)
        let view = Text("Hi").bold()
        let region = Region(row: 0, col: 0, width: 10, height: 1)
        view.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].style.bold == true)
    }

    @Test func dimPropagates() {
        var buffer = Buffer(width: 10, height: 1)
        let view = Text("Hi").dim()
        let region = Region(row: 0, col: 0, width: 10, height: 1)
        view.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].style.dim == true)
    }

    @Test func chainedModifiers() {
        var buffer = Buffer(width: 10, height: 1)
        let view = Text("Hi").foregroundColor(.green).bold().underline()
        let region = Region(row: 0, col: 0, width: 10, height: 1)
        view.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0].style.foreground == .green)
        #expect(buffer[0, 0].style.bold == true)
        #expect(buffer[0, 0].style.underline == true)
    }

    @Test func backgroundFillsRegion() {
        var buffer = Buffer(width: 5, height: 2)
        let view = Text("Hi").backgroundColor(.blue)
        let region = Region(row: 0, col: 0, width: 5, height: 2)
        view.render(into: &buffer, region: region, context: RenderContext())
        // Background fills entire region
        #expect(buffer[4, 1].style.background == .blue)
        // Text cells also get background
        #expect(buffer[0, 0].style.background == .blue)
    }

    @Test func hiddenPreservesSize() {
        let visible = Text("Hello")
        let hidden = Text("Hello").hidden()
        let sizeV = visible.sizeThatFits(SizeProposal(width: 20, height: 10))
        let sizeH = hidden.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(sizeV == sizeH)
    }

    @Test func hiddenDoesNotRender() {
        var buffer = Buffer(width: 10, height: 1)
        let view = Text("Hi").hidden()
        let region = Region(row: 0, col: 0, width: 10, height: 1)
        view.render(into: &buffer, region: region, context: RenderContext())
        #expect(buffer[0, 0] == .blank)
    }

    @Test func styleModifierNoSizeChange() {
        let plain = Text("Hello")
        let styled = Text("Hello").foregroundColor(.red).bold().italic()
        let sizePlain = plain.sizeThatFits(SizeProposal(width: 20, height: 10))
        let sizeStyled = styled.sizeThatFits(SizeProposal(width: 20, height: 10))
        #expect(sizePlain == sizeStyled)
    }
}
