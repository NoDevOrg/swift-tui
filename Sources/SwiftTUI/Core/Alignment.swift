/// Horizontal alignment within a vertical stack.
public enum HorizontalAlignment: Sendable {
    case leading
    case center
    case trailing
}

/// Vertical alignment within a horizontal stack.
public enum VerticalAlignment: Sendable {
    case top
    case center
    case bottom
}

/// Combined alignment for ZStack and frame positioning.
public enum Alignment: Sendable {
    case topLeading, top, topTrailing
    case leading, center, trailing
    case bottomLeading, bottom, bottomTrailing

    public var horizontal: HorizontalAlignment {
        switch self {
        case .topLeading, .leading, .bottomLeading: .leading
        case .top, .center, .bottom: .center
        case .topTrailing, .trailing, .bottomTrailing: .trailing
        }
    }

    public var vertical: VerticalAlignment {
        switch self {
        case .topLeading, .top, .topTrailing: .top
        case .leading, .center, .trailing: .center
        case .bottomLeading, .bottom, .bottomTrailing: .bottom
        }
    }
}

/// Layout axis for stack calculations.
public enum Axis: Sendable {
    case horizontal
    case vertical
}
