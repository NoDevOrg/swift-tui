/// Type-erased view for heterogeneous child collections (e.g., stack layout).
public struct AnyView: View {
    public typealias Body = Never

    private let box: any _AnyViewBox

    public init<V: View>(_ view: V) {
        if let any = view as? AnyView {
            self.box = any.box
        } else {
            self.box = _ViewBox(view: view)
        }
    }

    public func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        box.sizeThatFits(proposal)
    }

    public func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        box.render(into: &buffer, region: region, context: context)
    }
}

// MARK: - Internal box protocol

protocol _AnyViewBox {
    func sizeThatFits(_ proposal: SizeProposal) -> Size2D
    func render(into buffer: inout Buffer, region: Region, context: RenderContext)
}

private struct _ViewBox<V: View>: _AnyViewBox {
    let view: V

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        view.sizeThatFits(proposal)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        view.render(into: &buffer, region: region, context: context)
    }
}
