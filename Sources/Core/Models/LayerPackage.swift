//
//  LayerPackage.swift
//  SPMKit
//
//  Created by Jozef Lipovsky on 2026-12-03.
//

import PathKit

/// A layer package available for selection.
package struct LayerPackage: Sendable, Equatable, CustomStringConvertible {
    private let directory: String

    /// Creates a layer package choice.
    /// - Parameter path: The package directory.
    package init(path: Path) {
        directory = path.string
    }
}

package extension LayerPackage {
    /// The package directory.
    var path: Path {
        Path(directory)
    }

    /// CustomStringConvertible
    /// The manifest path displayed in the layer picker.
    var description: String {
        (path + "Package.swift").string
    }
}
