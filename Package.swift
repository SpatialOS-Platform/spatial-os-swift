// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SpatialOS",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "SpatialOS",
            targets: ["SpatialOS"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "SpatialOS",
            dependencies: [],
            path: "Sources/SpatialOS"
        ),
        .testTarget(
            name: "SpatialOSTests",
            dependencies: ["SpatialOS"],
            path: "Tests/SpatialOSTests"
        ),
    ]
)
