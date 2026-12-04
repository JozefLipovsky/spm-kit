// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "AppRoot",
    platforms: [
        .iOS(.v26),
        .macOS(.v26)
    ],
    products: [
        .library(name: "AppRoot", targets: ["AppRoot"])
    ],
    dependencies: [
        .package(path: "../Features")
    ],
    targets: [
        .target(
            name: "AppRoot",
            dependencies: [
                .product(name: "HomeFeature", package: "Features"),
                .product(name: "UserFeaeture", package: "Features")
            ]
        ),
        .testTarget(name: "AppRootTests")
    ]
)
