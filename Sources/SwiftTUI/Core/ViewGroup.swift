/// A view that provides multiple children for stack layout.
///
/// TupleView, Group, and similar containers conform to this protocol
/// so stacks can extract and lay out individual children.
protocol ViewGroup {
    var children: [AnyView] { get }
}
