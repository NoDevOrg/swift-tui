// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "swift-tui",
    platforms: [.macOS(.v14)],
    products: [
        .library(
            name: "SwiftTUI",
            targets: ["SwiftTUI"]
        ),
    ],
    targets: [
        .target(
            name: "SwiftTUI",
            path: "Sources/SwiftTUI"
        ),
        .executableTarget(
            name: "HelloWorld",
            dependencies: ["SwiftTUI"],
            path: "Examples/HelloWorld"
        ),
        .executableTarget(
            name: "StaticLayout",
            dependencies: ["SwiftTUI"],
            path: "Examples/StaticLayout"
        ),
        .executableTarget(
            name: "StyledLayout",
            dependencies: ["SwiftTUI"],
            path: "Examples/StyledLayout"
        ),
        .executableTarget(
            name: "Counter",
            dependencies: ["SwiftTUI"],
            path: "Examples/Counter"
        ),
        .executableTarget(
            name: "FormDemo",
            dependencies: ["SwiftTUI"],
            path: "Examples/FormDemo"
        ),
        .executableTarget(
            name: "TodoApp",
            dependencies: ["SwiftTUI"],
            path: "Examples/TodoApp"
        ),
        .executableTarget(
            name: "AgentChat",
            dependencies: ["SwiftTUI"],
            path: "Examples/AgentChat"
        ),
        .testTarget(
            name: "SwiftTUITests",
            dependencies: ["SwiftTUI"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
