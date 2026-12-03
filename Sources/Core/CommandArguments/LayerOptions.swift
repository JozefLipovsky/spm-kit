//
//  LayerOptions.swift
//  SPMKit
//
//  Created by Jozef Lipovsky on 2026-12-02.
//

import ArgumentParser

/// Options for selecting a layer package in a maintenance command.
package struct LayerOptions: ParsableArguments {
    @Option(help: "The layer directory whose package to edit in a layered project.")
    package var layer: String?

    package init() {}
}
