//
//  ProjectLayout.swift
//  SPMKit
//
//  Created by Jozef Lipovsky on 2026-11-28.
//

/// The package structure used by a project.
package enum ProjectLayout: String, Decodable, Sendable {
    /// A project managed by a single package manifest.
    case singlePackage = "single-package"
    /// A project containing a separate package for each layer.
    case layered = "layered"
}
