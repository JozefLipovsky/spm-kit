//
//  LayerPackageTests.swift
//  SPMKit
//
//  Created by Jozef Lipovsky on 2026-12-03.
//

import Core
import PathKit
import TestHelpers
import Testing

@Suite("LayerPackage Tests", .tags(.unit))
struct LayerPackageTests {
    @Test("path - with package directory - returns original path")
    func path_withPackageDirectory_returnsOriginalPath() {
        let path = Path("/project/Libraries/Core")
        let sut = LayerPackage(path: path)

        #expect(sut.path == path)
    }

    @Test("description - with package directory - returns layer name")
    func description_withPackageDirectory_returnsLayerName() {
        let sut = LayerPackage(path: Path("/project/Libraries/Core"))

        #expect(sut.description == "Core")
    }
}
