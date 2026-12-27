// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "GhostClient",
    platforms: [.macOS(.v12)],
    products: [
        .executable(name: "GhostClient", targets: ["GhostClient"])
    ],
    targets: [
        .executableTarget(name: "GhostClient")
    ]
)
