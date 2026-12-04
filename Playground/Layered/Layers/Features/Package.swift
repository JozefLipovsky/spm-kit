// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Features",
    platforms: [
        .iOS(.v26),
        .macOS(.v26)
    ],
    products: [
        .library(name: "HomeFeature", targets: ["HomeFeature"]),
        .library(name: "UserFeaeture", targets: ["UserFeaeture"])
    ],
    dependencies: [
        .package(path: "../Integration"),
        .package(path: "../Core")
    ],
    targets: [
        .target(name: "HomeFeature"),
        .testTarget(
            name: "HomeFeatureTests",
            dependencies: ["HomeFeature"]
        ),
        .target(
            name: "UserFeaeture",
            dependencies: [
                .product(name: "SharedViews", package: "Core"),
                .product(name: "PersistanceStore", package: "Integration"),
                .product(name: "ProviderSync", package: "Integration")
            ]
        ),
        .testTarget(
            name: "UserFeaetureTests",
            dependencies: ["UserFeaeture"]
        )
    ]
)
