// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Integration",
    platforms: [
        .iOS(.v26),
        .macOS(.v26)
    ],
    products: [
        .library(name: "ProviderSync", targets: ["ProviderSync"]),
        .library(name: "PersistanceStore", targets: ["PersistanceStore"])
    ],
    dependencies: [
        .package(path: "../Core"),
        .package(url: "https://github.com/pointfreeco/swift-dependencies.git", from: "1.17.1"),
        .package(url: "https://github.com/pointfreeco/swift-sharing.git", from: "2.10.1"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing.git", from: "1.19.6")
    ],
    targets: [
        .target(name: "ProviderSync"),
        .target(
            name: "PersistanceStore",
            dependencies: [
                .product(name: "DTOs", package: "Core")
            ]
        )
    ]
)
