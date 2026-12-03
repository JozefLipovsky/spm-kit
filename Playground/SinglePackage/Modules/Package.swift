// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "Modules",
    platforms: [
        .iOS(.v26),
        .tvOS(.v26),
        .macOS(.v26)
    ],
    products: [
        .library(
            name: "RootFeature",
            targets: ["RootFeature"]
        ),
        .library(
            name: "NetworkService",
            targets: ["NetworkService"]
        ),
        .library(
            name: "HomeFeature",
            targets: ["HomeFeature"]
        ),
        .library(
            name: "LibraryProduct",
            targets: ["RootFeature", "RootFeatureTests", "MacroTarget"]
        ),
        .library(
            name: "StaticLibraryProduct",
            type: .static,
            targets: ["RootFeature", "RootFeatureTests", "MacroTarget"]
        ),
        .library(
            name: "DynamicLibraryProduct",
            type: .dynamic,
            targets: ["RootFeature", "RootFeatureTests", "MacroTarget"]
        ),
        .executable(
            name: "ExecutableProduct",
            targets: ["ExecutableTarget", "RootFeature", "RootFeatureTests"]
        ),
        .plugin(
            name: "PluginProduct",
            targets: ["PluginTarget"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-configuration", from: "1.0.0"),
        .package(url: "https://github.com/pointfreeco/swift-dependencies.git", from: "1.10.1"),
        .package(url: "https://github.com/apple/swift-async-algorithms.git", from: "1.1.3"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "602.0.0-latest")
    ],
    targets: [
        .target(name: "RootFeature"),
        .testTarget(
            name: "RootFeatureTests",
            dependencies: [
                .target(name: "RootFeature")
            ]
        ),
        .target(
            name: "NetworkService",
            dependencies: [
                .product(name: "AsyncAlgorithms", package: "swift-async-algorithms"),
                .product(name: "ConfigurationTesting", package: "swift-configuration")
            ]
        ),
        .testTarget(
            name: "NetworkServiceTests",
            dependencies: [
                .target(name: "NetworkService")
            ]
        ),
        .target(
            name: "HomeFeature",
            dependencies: [
                .target(name: "NetworkService"),
                .product(name: "Configuration", package: "swift-configuration")
            ]
        ),
        .testTarget(
            name: "HomeFeatureTests",
            dependencies: [
                .target(name: "HomeFeature")
            ]
        ),
        .macro(
            name: "MacroTarget",
            dependencies: [
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax")
            ]
        ),
        .plugin(
            name: "PluginTarget",
            capability: .command(
                intent: .custom(verb: "plugin-target", description: "A custom command plugin"),
                permissions: []
            )
        ),
        .executableTarget(name: "ExecutableTarget")
    ]
)
