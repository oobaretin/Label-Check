// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LabelCheckCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "LabelCheckCore",
            targets: ["LabelCheckCore"]
        ),
    ],
    targets: [
        .target(
            name: "LabelCheckCore",
            path: "Sources/LabelCheckCore"
        ),
        .testTarget(
            name: "LabelCheckCoreTests",
            dependencies: ["LabelCheckCore"],
            path: "Tests/LabelCheckCoreTests"
        ),
    ]
)