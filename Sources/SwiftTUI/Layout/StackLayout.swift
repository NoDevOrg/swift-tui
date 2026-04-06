/// Shared layout algorithm for HStack and VStack.
enum StackLayout {

    struct ChildLayout {
        let size: Size2D
        let origin: (x: Int, y: Int)
    }

    /// Calculate layout for children along the given axis.
    static func layout(
        children: [AnyView],
        proposal: SizeProposal,
        axis: Axis,
        spacing: Int
    ) -> [ChildLayout] {
        let count = children.count
        guard count > 0 else { return [] }

        let totalSpacing = max(0, count - 1) * spacing
        let availableMain = mainSize(of: proposal, axis: axis) ?? 10000
        let availableCross = crossSize(of: proposal, axis: axis) ?? 10000
        let distributableMain = max(0, availableMain - totalSpacing)

        // Step 1: Get min sizes (propose 0 in main axis)
        let minSizes: [Size2D] = children.map { child in
            let p = makeProposal(main: 0, cross: availableCross, axis: axis)
            return child.sizeThatFits(p)
        }

        // Step 2: Classify flexible vs rigid
        // Probe with large main to see if child expands
        let expandedSizes: [Size2D] = children.map { child in
            let p = makeProposal(main: distributableMain, cross: availableCross, axis: axis)
            return child.sizeThatFits(p)
        }

        let flexibility: [Int] = (0..<count).map { i in
            mainDim(of: expandedSizes[i], axis: axis) - mainDim(of: minSizes[i], axis: axis)
        }

        // Step 3: Allocate space
        // First, give every child its min
        var allocated = minSizes.map { mainDim(of: $0, axis: axis) }
        var remaining = distributableMain - allocated.reduce(0, +)

        if remaining > 0 {
            // Sort indices by flexibility (least flexible first = gets filled first)
            let sortedIndices = (0..<count).sorted { flexibility[$0] < flexibility[$1] }
            var flexibleCount = sortedIndices.filter { flexibility[$0] > 0 }.count

            for idx in sortedIndices {
                guard flexibility[idx] > 0, remaining > 0 else { continue }
                let maxGrowth = flexibility[idx]
                let share = remaining / max(1, flexibleCount)
                let growth = min(maxGrowth, share)
                allocated[idx] += growth
                remaining -= growth
                flexibleCount -= 1
            }

            // Distribute any leftover to the most flexible children
            if remaining > 0 {
                let mostFlexible = sortedIndices.reversed()
                for idx in mostFlexible {
                    guard remaining > 0, flexibility[idx] > 0 else { continue }
                    allocated[idx] += 1
                    remaining -= 1
                }
            }
        }

        // Step 4: Final sizes — repropose with allocated main
        let finalSizes: [Size2D] = (0..<count).map { i in
            let p = makeProposal(main: allocated[i], cross: availableCross, axis: axis)
            return children[i].sizeThatFits(p)
        }

        // Step 5: Position children
        var results: [ChildLayout] = []
        var offset = 0
        for i in 0..<count {
            let origin: (x: Int, y: Int) = axis == .horizontal
                ? (x: offset, y: 0)
                : (x: 0, y: offset)
            results.append(ChildLayout(size: finalSizes[i], origin: origin))
            offset += mainDim(of: finalSizes[i], axis: axis) + (i < count - 1 ? spacing : 0)
        }

        return results
    }

    /// Calculate total size of a stack given its child layouts.
    static func totalSize(layouts: [ChildLayout], axis: Axis, spacing: Int) -> Size2D {
        guard !layouts.isEmpty else { return .zero }

        if axis == .horizontal {
            let totalWidth = layouts.reduce(0) { $0 + $1.size.width } + max(0, layouts.count - 1) * spacing
            let maxHeight = layouts.map(\.size.height).max() ?? 0
            return Size2D(width: totalWidth, height: maxHeight)
        } else {
            let maxWidth = layouts.map(\.size.width).max() ?? 0
            let totalHeight = layouts.reduce(0) { $0 + $1.size.height } + max(0, layouts.count - 1) * spacing
            return Size2D(width: maxWidth, height: totalHeight)
        }
    }

    // MARK: - Helpers

    private static func mainSize(of proposal: SizeProposal, axis: Axis) -> Int? {
        axis == .horizontal ? proposal.width : proposal.height
    }

    private static func crossSize(of proposal: SizeProposal, axis: Axis) -> Int? {
        axis == .horizontal ? proposal.height : proposal.width
    }

    private static func mainDim(of size: Size2D, axis: Axis) -> Int {
        axis == .horizontal ? size.width : size.height
    }

    private static func makeProposal(main: Int, cross: Int, axis: Axis) -> SizeProposal {
        axis == .horizontal
            ? SizeProposal(width: main, height: cross)
            : SizeProposal(width: cross, height: main)
    }
}
