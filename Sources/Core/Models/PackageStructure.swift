//
//  PackageStructure.swift
//  SPMKit
//
//  Created by Jozef Lipovsky on 2026-12-02.
//

import PathKit

/// The configured project layout and its validated package directories.
package struct PackageStructure: Sendable {
    /// The configured package layout.
    package let layout: ProjectLayout

    private let modulesDirectory: String
    private let packageDirectories: [String]

    /// Creates a package structure from validated directories.
    /// - Parameters:
    ///   - layout: The configured package layout.
    ///   - modulesPath: The configured modules directory.
    ///   - packagePaths: The package directories.
    init(layout: ProjectLayout, modulesPath: Path, packagePaths: [Path]) {
        self.layout = layout
        modulesDirectory = modulesPath.string
        packageDirectories = packagePaths.map(\.string)
    }
}

package extension PackageStructure {
    /// The configured modules directory.
    var modulesPath: Path {
        Path(modulesDirectory)
    }

    /// The package directories.
    var packagePaths: [Path] {
        packageDirectories.map { Path($0) }
    }
}
