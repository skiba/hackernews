// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "HNReader",
    platforms: [
        .iOS(.v18),
        .macOS(.v15)
    ],
    products: [
        .library(
            name: "HNReader",
            targets: ["HNReader"]),
    ],
    dependencies: [
        .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.7.0"),
    ],
    targets: [
        .target(
            name: "HNReader",
            dependencies: ["SwiftSoup"]),
        .testTarget(
            name: "HNReaderTests",
            dependencies: ["HNReader"]),
    ]
)
