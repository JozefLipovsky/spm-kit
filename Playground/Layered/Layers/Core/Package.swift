// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Core",
    platforms: [
        .iOS(.v26),
        .macOS(.v26)
    ],
    products: [
        .library(name: "DTOs", targets: ["DTOs"]),
        .library(name: "SharedViews", targets: ["SharedViews"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-async-algorithms.git", from: "1.1.3"),
    ],
    targets: [
        .target(name: "DTOs"),
        .target(name: "SharedViews"),
        .target(name: "DesignSystem"),
    ]
)
