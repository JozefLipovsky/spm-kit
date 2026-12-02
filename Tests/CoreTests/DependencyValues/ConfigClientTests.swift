//
//  ConfigClientTests.swift
//  SPMKit
//
//  Created by Jozef Lipovsky on 2025-12-21.
//

import Core
import Dependencies
import DependenciesTestSupport
import Foundation
import PathKit
import TestHelpers
import Testing

// swiftlint:disable type_body_length
@Suite("ConfigClient Tests", .tags(.integration), .dependencies { $0.configClient = .liveValue })
struct ConfigClientTests {
    @Dependency(\.configClient) var sut

    @Test("layout - when key is missing - throws layoutNotFound error")
    func layout_whenKeyIsMissing_throwsLayoutNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeMalformedConfigFixture(at: tempPath, malformation: .misspelledLayoutKey)

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.layout(atConfigPath: configPath)
        }

        // Then
        #expect(error == .layoutNotFound)
    }

    @Test("layout - with single-package config - returns single-package layout")
    func layout_withSinglePackageConfig_returnsSinglePackageLayout() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .singlePackage)

        // When
        let result = try await sut.layout(atConfigPath: configPath)

        // Then
        #expect(result == .singlePackage)
    }

    @Test("layout - with layered config - returns layered layout")
    func layout_withLayeredConfig_returnsLayeredLayout() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .layered, modulesPath: "Layers")

        // When
        let result = try await sut.layout(atConfigPath: configPath)

        // Then
        #expect(result == .layered)
    }

    @Test("layout - with unsupported value - throws initializationFailed error")
    func layout_withUnsupportedValue_throwsInitializationFailedError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeMalformedConfigFixture(at: tempPath, malformation: .unsupportedLayout)

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.layout(atConfigPath: configPath)
        }

        // Then
        switch error {
            case .initializationFailed:
                break
            default:
                Issue.record("Expected initializationFailed error.")
        }
    }

    @Test("layout - with null value - throws initializationFailed error")
    func layout_withNullValue_throwsInitializationFailedError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeMalformedConfigFixture(at: tempPath, malformation: .nullLayout)

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.layout(atConfigPath: configPath)
        }

        // Then
        switch error {
            case .initializationFailed:
                break
            default:
                Issue.record("Expected initializationFailed error.")
        }
    }

    @Test("layout - when YAML is malformed - throws initializationFailed error")
    func layout_whenYAMLIsMalformed_throwsInitializationFailedError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeMalformedConfigFixture(at: tempPath, malformation: .malformedYAML)

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.layout(atConfigPath: configPath)
        }

        // Then
        switch error {
            case .initializationFailed:
                break
            default:
                Issue.record("Expected initializationFailed error.")
        }
    }

    @Test("modulesPath - with valid config - returns absolute path to modules directory")
    func modulesPath_withValidConfig_returnsAbsolutePathToModulesDirectory() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .singlePackage)
        let modulesPath = tempPath + "Modules"
        try modulesPath.mkpath()
        try (modulesPath + "Package.swift").write("")

        // When
        let result = try await sut.modulesPath(atConfigPath: configPath)

        // Then
        #expect(result == modulesPath)
    }

    @Test("modulesPath - when modules directory does not exist - throws modulesDirectoryNotFound error")
    func modulesPath_whenModulesDirectoryDoesNotExist_throwsModulesDirectoryNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .singlePackage, modulesPath: "Missing")

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        let expectedPath = (tempPath + "Missing").string
        #expect(error == .modulesDirectoryNotFound(path: expectedPath))
    }

    @Test("modulesPath - when config file not found - throws initializationFailed error")
    func modulesPath_whenConfigFileNotFound_throwsInitializationFailedError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = tempPath + "non-existent.yaml"

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        let errorDescription = try #require(error?.localizedDescription)
        #expect(errorDescription.contains("Failed to initialize configuration"))
    }

    @Test("modulesPath - when modules-path key is missing - throws modulesPathNotFound error")
    func modulesPath_whenKeyMissing_throwsModulesPathNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeMalformedConfigFixture(at: tempPath, malformation: .missingModulesPath)

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        #expect(error == .modulesPathNotFound)
    }

    @Test("modulesPath - when modules path is a file - throws modulesDirectoryNotFound error")
    func modulesPath_whenModulesPathIsAFile_throwsModulesDirectoryNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .singlePackage)
        let modulesPath = tempPath + "Modules"
        try modulesPath.write("")

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        #expect(error == .modulesDirectoryNotFound(path: modulesPath.string))
    }

    @Test("modulesPath - when single-package manifest is missing - throws packageManifestNotFound error")
    func modulesPath_whenSinglePackageManifestIsMissing_throwsPackageManifestNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .singlePackage)
        let modulesPath = tempPath + "Modules"
        try modulesPath.mkpath()

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        let expectedPath = (modulesPath + "Package.swift").string
        #expect(error == .packageManifestNotFound(path: expectedPath))
    }

    @Test("modulesPath - when single-package contains only a child package - throws packageManifestNotFound error")
    func modulesPath_whenSinglePackageContainsOnlyAChildPackage_throwsPackageManifestNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .singlePackage)
        let modulesPath = tempPath + "Modules"
        let childPath = modulesPath + "Core"
        try childPath.mkpath()
        try (childPath + "Package.swift").write("")

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        let expectedPath = (modulesPath + "Package.swift").string
        #expect(error == .packageManifestNotFound(path: expectedPath))
    }

    @Test("modulesPath - when single-package manifest is a directory - throws packageManifestNotFound error")
    func modulesPath_whenSinglePackageManifestIsADirectory_throwsPackageManifestNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .singlePackage)
        let manifestPath = tempPath + "Modules/Package.swift"
        try manifestPath.mkpath()

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        #expect(error == .packageManifestNotFound(path: manifestPath.string))
    }

    @Test("modulesPath - with valid layered structure and unrelated entries - returns modules root")
    func modulesPath_withValidLayeredStructureAndUnrelatedEntries_returnsModulesRoot() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .layered)
        let modulesPath = tempPath + "Modules"
        try (modulesPath + "Core").mkpath()
        try (modulesPath + "Core/Package.swift").write("")
        try (modulesPath + "Features").mkpath()
        try (modulesPath + "Features/Package.swift").write("")
        try (modulesPath + "Documentation").mkpath()
        try (modulesPath + "README.md").write("")

        // When
        let result = try await sut.modulesPath(atConfigPath: configPath)

        // Then
        #expect(result == modulesPath)
    }

    @Test(
        "modulesPath - when layered root has a manifest alongside a child package - throws unexpectedRootManifest error"
    )
    func modulesPath_whenLayeredRootHasManifest_throwsUnexpectedRootManifestError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .layered)
        let modulesPath = tempPath + "Modules"
        try (modulesPath + "Core").mkpath()
        try (modulesPath + "Core/Package.swift").write("")
        let manifestPath = modulesPath + "Package.swift"
        try manifestPath.write("")

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        #expect(error == .unexpectedRootManifest(path: manifestPath.string))
    }

    @Test("modulesPath - when layered root is empty - throws layerPackagesNotFound error")
    func modulesPath_whenLayeredRootIsEmpty_throwsLayerPackagesNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .layered)
        let modulesPath = tempPath + "Modules"
        try modulesPath.mkpath()

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        #expect(error == .layerPackagesNotFound(path: modulesPath.string))
    }

    @Test("modulesPath - when layered root contains only unrelated entries - throws layerPackagesNotFound error")
    func modulesPath_whenLayeredRootContainsOnlyUnrelatedEntries_throwsLayerPackagesNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .layered)
        let modulesPath = tempPath + "Modules"
        try (modulesPath + "Documentation").mkpath()
        try (modulesPath + "README.md").write("")

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        #expect(error == .layerPackagesNotFound(path: modulesPath.string))
    }

    @Test("modulesPath - when layered package is nested too deeply - throws layerPackagesNotFound error")
    func modulesPath_whenLayeredPackageIsNestedTooDeeply_throwsLayerPackagesNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .layered)
        let modulesPath = tempPath + "Modules"
        let nestedPackagePath = modulesPath + "Group/Core"
        try nestedPackagePath.mkpath()
        try (nestedPackagePath + "Package.swift").write("")

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        #expect(error == .layerPackagesNotFound(path: modulesPath.string))
    }

    @Test("modulesPath - when layered child manifest is a directory - throws layerPackagesNotFound error")
    func modulesPath_whenLayeredChildManifestIsADirectory_throwsLayerPackagesNotFoundError() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .layered)
        let modulesPath = tempPath + "Modules"
        try (modulesPath + "Core/Package.swift").mkpath()

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.modulesPath(atConfigPath: configPath)
        }

        // Then
        #expect(error == .layerPackagesNotFound(path: modulesPath.string))
    }

    @Test("swiftFormatConfigPath - with valid config - returns absolute path to swift format config file")
    func swiftFormatConfigPath_withValidConfig_returnsAbsolutePathToSwiftFormatConfigFile() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .singlePackage)
        let swiftFormatConfigPath = tempPath + ".swift-format"
        try swiftFormatConfigPath.write("some swift format config content")

        // When
        let result = try await sut.swiftFormatConfigPath(atConfigPath: configPath)

        // Then
        #expect(result == swiftFormatConfigPath)
    }

    @Test("swiftFormatConfigPath - when swift format file does not exist - throws swiftFormatConfigNotFound error")
    func swiftFormatConfigPath_whenSwiftFormatFileDoesNotExist_throwsSwiftFormatConfigNotFound_error() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeConfigFixture(at: tempPath, layout: .singlePackage)

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.swiftFormatConfigPath(atConfigPath: configPath)
        }

        // Then
        let expectedPath = (tempPath + ".swift-format").string
        #expect(error == .swiftFormatConfigNotFound(path: expectedPath))
    }

    @Test("swiftFormatConfigPath - when swift-format key is missing - throws swiftFormatConfigPathNotFound error")
    func swiftFormatConfigPath_whenKeyIsMissing_throwsSwiftFormatConfigPathNotFound_error() async throws {
        // Given
        let tempPath = try Path.uniqueTemporary()
        defer { try? tempPath.delete() }

        let configPath = try writeMalformedConfigFixture(at: tempPath, malformation: .missingSwiftFormatConfigPath)

        let error = await #expect(throws: ConfigClient.Error.self) {
            // When
            _ = try await sut.swiftFormatConfigPath(atConfigPath: configPath)
        }

        // Then
        #expect(error == .swiftFormatConfigPathNotFound)
    }
}
// swiftlint:enable type_body_length

private extension ConfigClientTests {
    enum ConfigMalformation {
        case misspelledLayoutKey
        case unsupportedLayout
        case nullLayout
        case malformedYAML
        case missingModulesPath
        case missingSwiftFormatConfigPath
    }

    func writeMalformedConfigFixture(at projectPath: Path, malformation: ConfigMalformation) throws -> Path {
        let configPath = try writeConfigFixture(at: projectPath, layout: .singlePackage)
        var yaml: String = try configPath.read(.utf8)

        switch malformation {
            case .misspelledLayoutKey:
                yaml = yaml.replacingOccurrences(of: "layout:", with: "layuot:")
            case .unsupportedLayout:
                yaml = yaml.replacingOccurrences(of: "layout: single-package", with: "layout: unknown")
            case .nullLayout:
                yaml = yaml.replacingOccurrences(of: "layout: single-package", with: "layout: null")
            case .malformedYAML:
                yaml = "layout: ["
            case .missingModulesPath:
                yaml = yaml.replacingOccurrences(of: "modules-path: Modules\n", with: "")
            case .missingSwiftFormatConfigPath:
                yaml = yaml.replacingOccurrences(of: "swift-format-config-path: .swift-format", with: "")
        }

        try configPath.write(yaml)
        return configPath
    }

    func writeConfigFixture(
        at projectPath: Path,
        layout: ProjectLayout,
        modulesPath: String = "Modules"
    ) throws -> Path {
        let configPath = projectPath + "spm-kit-config.yaml"
        try configPath.write(
            """
            layout: \(layout.rawValue)
            modules-path: \(modulesPath)
            swift-format-config-path: .swift-format
            """
        )
        return configPath
    }
}

@Suite("ConfigClient.Error Tests", .tags(.unit))
struct ConfigClientErrorTests {
    @Test("errorDescription - with initializationFailed - returns correctly formatted message")
    func errorDescription_withInitializationFailed_returnsCorrectlyFormattedMessage() {
        // Given, When
        let sut = ConfigClient.Error.initializationFailed(underlyingError: "Stub error")

        // Then
        #expect(sut.errorDescription == "Failed to initialize configuration: Stub error")
    }

    @Test("errorDescription - with layoutNotFound - returns correctly formatted message")
    func errorDescription_withLayoutNotFound_returnsCorrectlyFormattedMessage() {
        // Given, When
        let sut = ConfigClient.Error.layoutNotFound

        // Then
        #expect(
            sut.errorDescription
                == """
                Missing required 'layout' in spm-kit-config.yaml. It selects project structure.
                Add one of the following options:
                  layout: single-package
                  layout: layered
                If the key is present, check its spelling.
                See https://github.com/JozefLipovsky/spm-kit#project-layouts for examples.
                """
        )
    }

    @Test("errorDescription - with modulesPathNotFound - returns correctly formatted message")
    func errorDescription_withModulesPathNotFound_returnsCorrectlyFormattedMessage() {
        // Given, When
        let sut = ConfigClient.Error.modulesPathNotFound

        // Then
        #expect(sut.errorDescription == "Could not find a 'modules-path' in the spm-kit-config.yaml configuration.")
    }

    @Test("errorDescription - with modulesDirectoryNotFound - returns correctly formatted message")
    func errorDescription_withModulesDirectoryNotFound_returnsCorrectlyFormattedMessage() {
        // Given, When
        let path = "/path/to/Modules"
        let sut = ConfigClient.Error.modulesDirectoryNotFound(path: path)

        // Then
        #expect(sut.errorDescription == "The modules directory at '/path/to/Modules' could not be found.")
    }

    @Test("errorDescription - with packageManifestNotFound - returns correctly formatted message")
    func errorDescription_withPackageManifestNotFound_returnsCorrectlyFormattedMessage() {
        // Given, When
        let path = "/path/to/Modules/Package.swift"
        let sut = ConfigClient.Error.packageManifestNotFound(path: path)

        // Then
        let expectedError =
            "The 'single-package' layout requires a Package.swift file at '/path/to/Modules/Package.swift'."
        #expect(sut.errorDescription == expectedError)
    }

    @Test("errorDescription - with unexpectedRootManifest - returns correctly formatted message")
    func errorDescription_withUnexpectedRootManifest_returnsCorrectlyFormattedMessage() {
        // Given, When
        let path = "/path/to/Modules/Package.swift"
        let sut = ConfigClient.Error.unexpectedRootManifest(path: path)

        // Then
        let expectedError = """
            The 'layered' layout does not allow Package.swift at '/path/to/Modules/Package.swift'.
            Each layer must contain its own manifest.
            """
        #expect(sut.errorDescription == expectedError)
    }

    @Test("errorDescription - with layerPackagesNotFound - returns correctly formatted message")
    func errorDescription_withLayerPackagesNotFound_returnsCorrectlyFormattedMessage() {
        // Given, When
        let path = "/path/to/Modules"
        let sut = ConfigClient.Error.layerPackagesNotFound(path: path)

        // Then
        let expectedError = """
            The 'layered' layout requires at least one immediate child package directory
            containing Package.swift in '/path/to/Modules'.
            """
        #expect(sut.errorDescription == expectedError)
    }

    @Test("errorDescription - with swiftFormatConfigNotFound - returns correctly formatted message")
    func errorDescription_withSwiftFormatConfigNotFound_returnsCorrectlyFormattedMessage() {
        // Given, When
        let path = "/path/to/.swift-format"
        let sut = ConfigClient.Error.swiftFormatConfigNotFound(path: path)

        // Then
        #expect(sut.errorDescription == "The Swift format config file at '/path/to/.swift-format' could not be found.")
    }

    @Test("errorDescription - with swiftFormatConfigPathNotFound - returns correctly formatted message")
    func errorDescription_withSwiftFormatConfigPathNotFound_returnsCorrectlyFormattedMessage() {
        // Given, When
        let sut = ConfigClient.Error.swiftFormatConfigPathNotFound

        // Then
        let expectedError = "Could not find a 'swift-format-config-path' in the spm-kit-config.yaml configuration."
        #expect(sut.errorDescription == expectedError)
    }
}
