// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NetworkStatusBar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "NetworkStatusBar",
            targets: ["NetworkStatusBar"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "NetworkStatusBar",
            dependencies: [],
            path: "Sources"
        )
    ]
)
