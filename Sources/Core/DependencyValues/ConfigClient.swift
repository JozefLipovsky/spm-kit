//
//  ConfigClient.swift
//  SPMKit
//
//  Created by Jozef Lipovsky on 2025-12-18.
//

import Dependencies
import DependenciesMacros
import Foundation
import PathKit
import Yams

/// A client for retrieving project configuration values from the 'spm-kit-config.yaml' file.
@DependencyClient
package struct ConfigClient: Sendable {
    /// Resolves the modules directory and validates its structure against the configured layout.
    /// - Parameters:
    ///   - configPath: The absolute path to the 'spm-kit-config.yaml' file.
    /// - Returns: The absolute path to the modules directory.
    package var modulesPath: @Sendable (_ atConfigPath: Path) async throws -> Path

    /// Resolves the package directories and validates their structure without evaluating their manifests.
    /// - Parameters:
    ///   - configPath: The absolute path to the 'spm-kit-config.yaml' file.
    /// - Returns: The configured layout, modules directory, and package directories.
    package var packageStructure: @Sendable (_ atConfigPath: Path) async throws -> PackageStructure

    /// Retrieves the path to the Swift format configuration file from the configuration file.
    /// - Parameters:
    ///   - configPath: The absolute path to the 'spm-kit-config.yaml' file.
    /// - Returns: The absolute path to the Swift format configuration file.
    package var swiftFormatConfigPath: @Sendable (_ atConfigPath: Path) async throws -> Path
}

extension ConfigClient: DependencyKey {
    /// The live implementation of `ConfigClient`.
    package static var liveValue: Self {
        Self(
            modulesPath: { configPath in
                let config = try projectConfig(at: configPath)
                return try config.packageStructure(configPath: configPath).modulesPath
            },
            packageStructure: { configPath in
                let config = try projectConfig(at: configPath)
                return try config.packageStructure(configPath: configPath)
            },
            swiftFormatConfigPath: { configPath in
                let config = try projectConfig(at: configPath)
                return try config.swiftFormatConfigPath(configPath: configPath)
            }
        )
    }
}

package extension DependencyValues {
    /// A client for managing project configuration.
    var configClient: ConfigClient {
        get { self[ConfigClient.self] }
        set { self[ConfigClient.self] = newValue }
    }
}

package extension ConfigClient {
    /// Errors that can be thrown by the ConfigClient.
    enum Error: LocalizedError, Equatable {
        /// An error indicating that reading or decoding the configuration failed.
        case initializationFailed(underlyingError: String)
        /// An error indicating that the 'layout' key was not found in the configuration.
        case layoutNotFound
        /// An error indicating that the 'modules-path' key was not found in the configuration.
        case modulesPathNotFound
        /// An error indicating that the resolved modules directory path does not exist.
        case modulesDirectoryNotFound(path: String)
        /// An error indicating that the single-package manifest is missing or is not a file.
        case packageManifestNotFound(path: String)
        /// An error indicating that a layered project contains a manifest at its modules root.
        case unexpectedRootManifest(path: String)
        /// An error indicating that a layered project has no immediate child packages.
        case layerPackagesNotFound(path: String)
        /// An error indicating that the resolved Swift format config file path does not exist.
        case swiftFormatConfigNotFound(path: String)
        /// An error indicating that the 'swift-format-config-path' key was not found in the configuration.
        case swiftFormatConfigPathNotFound

        package var errorDescription: String? {
            switch self {
                case .initializationFailed(let underlyingError):
                    return "Failed to initialize configuration: \(underlyingError)"
                case .layoutNotFound:
                    return """
                        Missing required 'layout' in spm-kit-config.yaml. It selects project structure.
                        Add one of the following options:
                          layout: single-package
                          layout: layered
                        If the key is present, check its spelling.
                        See https://github.com/JozefLipovsky/spm-kit#project-layouts for examples.
                        """
                case .modulesPathNotFound:
                    return "Could not find a 'modules-path' in the spm-kit-config.yaml configuration."
                case .modulesDirectoryNotFound(let path):
                    return "The modules directory at '\(path)' could not be found."
                case .packageManifestNotFound(let path):
                    return "The 'single-package' layout requires a Package.swift file at '\(path)'."
                case .unexpectedRootManifest(let path):
                    return """
                        The 'layered' layout does not allow Package.swift at '\(path)'.
                        Each layer must contain its own manifest.
                        """
                case .layerPackagesNotFound(let path):
                    return """
                        The 'layered' layout requires at least one immediate child package directory
                        containing Package.swift in '\(path)'.
                        """
                case .swiftFormatConfigNotFound(let path):
                    return "The Swift format config file at '\(path)' could not be found."
                case .swiftFormatConfigPathNotFound:
                    return "Could not find a 'swift-format-config-path' in the spm-kit-config.yaml configuration."
            }
        }
    }
}

private extension ConfigClient.ProjectConfig {
    func packageStructure(configPath: Path) throws -> PackageStructure {
        let modulesPath = configPath.parent() + modulesPath
        guard modulesPath.isDirectory else {
            throw ConfigClient.Error.modulesDirectoryNotFound(path: modulesPath.string)
        }

        let packagePaths: [Path]

        switch layout {
            case .singlePackage:
                let manifestPath = modulesPath + "Package.swift"
                guard manifestPath.isFile else {
                    throw ConfigClient.Error.packageManifestNotFound(path: manifestPath.string)
                }
                packagePaths = [modulesPath]

            case .layered:
                let unexpectedRootManifestPath = modulesPath + "Package.swift"
                guard !unexpectedRootManifestPath.exists else {
                    throw ConfigClient.Error.unexpectedRootManifest(path: unexpectedRootManifestPath.string)
                }

                packagePaths = try modulesPath.children()
                    .filter { $0.isDirectory && ($0 + "Package.swift").isFile }
                    .sorted { $0.lastComponent < $1.lastComponent }

                guard !packagePaths.isEmpty else {
                    throw ConfigClient.Error.layerPackagesNotFound(path: modulesPath.string)
                }
        }

        return .init(layout: layout, modulesPath: modulesPath, packagePaths: packagePaths)
    }

    func swiftFormatConfigPath(configPath: Path) throws -> Path {
        let swiftFormatConfigPath = configPath.parent() + self.swiftFormatConfigPath
        guard swiftFormatConfigPath.exists else {
            throw ConfigClient.Error.swiftFormatConfigNotFound(path: swiftFormatConfigPath.string)
        }

        return swiftFormatConfigPath
    }
}

private extension ConfigClient {
    struct ProjectConfig: Decodable {
        let layout: ProjectLayout
        let modulesPath: String
        let swiftFormatConfigPath: String

        enum CodingKeys: String, CodingKey {
            case layout
            case modulesPath = "modules-path"
            case swiftFormatConfigPath = "swift-format-config-path"
        }

        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            modulesPath = try container.decode(String.self, forKey: .modulesPath)
            swiftFormatConfigPath = try container.decode(String.self, forKey: .swiftFormatConfigPath)
            layout = try container.decode(ProjectLayout.self, forKey: .layout)
        }
    }

    static func projectConfig(at configPath: Path) throws -> ProjectConfig {
        do {
            return try YAMLDecoder().decode(ProjectConfig.self, from: configPath.read(.utf8))
        } catch DecodingError.keyNotFound(let key, _) where key.stringValue == "layout" {
            throw Error.layoutNotFound
        } catch DecodingError.keyNotFound(let key, _) where key.stringValue == "modules-path" {
            throw Error.modulesPathNotFound
        } catch DecodingError.keyNotFound(let key, _) where key.stringValue == "swift-format-config-path" {
            throw Error.swiftFormatConfigPathNotFound
        } catch {
            throw Error.initializationFailed(underlyingError: error.localizedDescription)
        }
    }
}
