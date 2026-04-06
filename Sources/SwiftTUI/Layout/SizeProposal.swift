/// A size proposal from a parent to a child during layout.
/// `nil` means "use your ideal size", `0` means "use your minimum size".
public struct SizeProposal: Equatable, Sendable {
    public var width: Int?
    public var height: Int?

    public init(width: Int? = nil, height: Int? = nil) {
        self.width = width
        self.height = height
    }

    /// Proposal offering unlimited space (use ideal size).
    public static let unspecified = SizeProposal()

    /// Proposal offering zero space (use minimum size).
    public static let zero = SizeProposal(width: 0, height: 0)
}
