/// Style of box-drawing characters for borders.
public enum BorderStyle: Sendable {
    case single
    case rounded
    case heavy
    case double

    var topLeft: Character {
        switch self {
        case .single:  "┌"
        case .rounded:  "╭"
        case .heavy:    "┏"
        case .double:   "╔"
        }
    }

    var topRight: Character {
        switch self {
        case .single:  "┐"
        case .rounded:  "╮"
        case .heavy:    "┓"
        case .double:   "╗"
        }
    }

    var bottomLeft: Character {
        switch self {
        case .single:  "└"
        case .rounded:  "╰"
        case .heavy:    "┗"
        case .double:   "╚"
        }
    }

    var bottomRight: Character {
        switch self {
        case .single:  "┘"
        case .rounded:  "╯"
        case .heavy:    "┛"
        case .double:   "╝"
        }
    }

    var horizontal: Character {
        switch self {
        case .single, .rounded:  "─"
        case .heavy:              "━"
        case .double:             "═"
        }
    }

    var vertical: Character {
        switch self {
        case .single, .rounded:  "│"
        case .heavy:              "┃"
        case .double:             "║"
        }
    }
}

/// Modifier that draws a border around a view.
struct _BorderModifier<Content: View>: View {
    typealias Body = Never

    let content: Content
    let borderStyle: BorderStyle

    func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
        let innerProposal = SizeProposal(
            width: proposal.width.map { max(0, $0 - 2) },
            height: proposal.height.map { max(0, $0 - 2) }
        )
        let innerSize = content.sizeThatFits(innerProposal)
        return Size2D(width: innerSize.width + 2, height: innerSize.height + 2)
    }

    func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
        guard region.width >= 2, region.height >= 2 else { return }

        let style = context.style
        let bs = borderStyle

        let top = region.row
        let bottom = region.row + region.height - 1
        let left = region.col
        let right = region.col + region.width - 1

        // Corners
        buffer[left, top] = Cell(character: bs.topLeft, style: style)
        buffer[right, top] = Cell(character: bs.topRight, style: style)
        buffer[left, bottom] = Cell(character: bs.bottomLeft, style: style)
        buffer[right, bottom] = Cell(character: bs.bottomRight, style: style)

        // Horizontal edges
        for col in (left + 1) ..< right {
            buffer[col, top] = Cell(character: bs.horizontal, style: style)
            buffer[col, bottom] = Cell(character: bs.horizontal, style: style)
        }

        // Vertical edges
        for row in (top + 1) ..< bottom {
            buffer[left, row] = Cell(character: bs.vertical, style: style)
            buffer[right, row] = Cell(character: bs.vertical, style: style)
        }

        // Render content in inner region
        let innerRegion = Region(
            row: region.row + 1,
            col: region.col + 1,
            width: region.width - 2,
            height: region.height - 2
        )
        content.render(into: &buffer, region: innerRegion, context: context)
    }
}

extension View {
    /// Draws a border around this view using box-drawing characters.
    public func border(_ style: BorderStyle = .single) -> some View {
        _BorderModifier(content: self, borderStyle: style)
    }
}
