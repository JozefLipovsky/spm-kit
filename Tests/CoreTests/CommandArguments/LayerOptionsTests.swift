//
//  LayerOptionsTests.swift
//  SPMKit
//
//  Created by Jozef Lipovsky on 2026-12-02.
//

import Core
import TestHelpers
import Testing

@Suite("LayerOptions Tests", .tags(.unit))
struct LayerOptionsTests {
    @Test("parse() - without layer option - leaves layer unset")
    func parse_withoutLayerOption_leavesLayerUnset() throws {
        let sut = try LayerOptions.parse([])

        #expect(sut.layer == nil)
    }

    @Test("parse() - with layer option - sets layer name")
    func parse_withLayerOption_setsLayerName() throws {
        let sut = try LayerOptions.parse(["--layer", "Features"])

        #expect(sut.layer == "Features")
    }
}
