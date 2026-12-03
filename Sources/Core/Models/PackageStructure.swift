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

    /// The configured modules directory.
    package var modulesPath: Path { Path(modulesDirectory) }

    /// The package directories, ordered by directory name.
    package var packagePaths: [Path] { packageDirectories.map { Path($0) } }

    private let modulesDirectory: String
    private let packageDirectories: [String]

    init(layout: ProjectLayout, modulesPath: Path, packagePaths: [Path]) {
        self.layout = layout
        modulesDirectory = modulesPath.string
        packageDirectories = packagePaths.map(\.string)
    }
}
