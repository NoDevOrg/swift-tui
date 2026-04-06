/// A transparent container that passes its children through to the parent layout.
/// `Group { A; B; C }` inside a VStack gives the VStack 3 children, not 1.
public struct Group<Content: View>: View {
    public typealias Body = Content

    let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: Content { content }
}

extension Group: ViewGroup where Content: ViewGroup {
    var children: [AnyView] {
        content.children
    }
}
