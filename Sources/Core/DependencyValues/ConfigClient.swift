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
    /// Retrieves the project layout from the configuration file.
    /// - Parameters:
    ///   - configPath: The absolute path to the 'spm-kit-config.yaml' file.
    /// - Returns: The project layout, defaulting to single-package when the key is absent.
    package var layout: @Sendable (_ atConfigPath: Path) async throws -> ProjectLayout

    /// Retrieves the path to the modules directory from the configuration file.
    /// - Parameters:
    ///   - configPath: The absolute path to the 'spm-kit-config.yaml' file.
    /// - Returns: The absolute path to the modules directory.
    package var modulesPath: @Sendable (_ atConfigPath: Path) async throws -> Path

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
            layout: { configPath in
                try projectConfig(at: configPath).layout
            },
            modulesPath: { configPath in
                let config = try projectConfig(at: configPath)
                return try config.modulesPath(configPath: configPath)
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
        /// An error indicating that the 'modules-path' key was not found in the configuration.
        case modulesPathNotFound
        /// An error indicating that the resolved modules directory path does not exist.
        case modulesDirectoryNotFound(path: String)
        /// An error indicating that the resolved Swift format config file path does not exist.
        case swiftFormatConfigNotFound(path: String)
        /// An error indicating that the 'swift-format-config-path' key was not found in the configuration.
        case swiftFormatConfigPathNotFound

        package var errorDescription: String? {
            switch self {
                case .initializationFailed(let underlyingError):
                    return "Failed to initialize configuration: \(underlyingError)"
                case .modulesPathNotFound:
                    return "Could not find a 'modules-path' in the spm-kit-config.yaml configuration."
                case .modulesDirectoryNotFound(let path):
                    return "The modules directory at '\(path)' could not be found."
                case .swiftFormatConfigNotFound(let path):
                    return "The Swift format config file at '\(path)' could not be found."
                case .swiftFormatConfigPathNotFound:
                    return "Could not find a 'swift-format-config-path' in the spm-kit-config.yaml configuration."
            }
        }
    }
}

private extension ConfigClient.ProjectConfig {
    func modulesPath(configPath: Path) throws -> Path {
        let modulesPath = configPath.parent() + self.modulesPath
        guard modulesPath.exists else {
            throw ConfigClient.Error.modulesDirectoryNotFound(path: modulesPath.string)
        }

        return modulesPath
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
            if container.contains(.layout) {
                layout = try container.decode(ProjectLayout.self, forKey: .layout)
            } else {
                layout = .singlePackage
            }
            modulesPath = try container.decode(String.self, forKey: .modulesPath)
            swiftFormatConfigPath = try container.decode(String.self, forKey: .swiftFormatConfigPath)
        }
    }

    static func projectConfig(at configPath: Path) throws -> ProjectConfig {
        do {
            return try YAMLDecoder().decode(ProjectConfig.self, from: configPath.read(.utf8))
        } catch DecodingError.keyNotFound(let key, _) where key.stringValue == "modules-path" {
            throw Error.modulesPathNotFound
        } catch DecodingError.keyNotFound(let key, _) where key.stringValue == "swift-format-config-path" {
            throw Error.swiftFormatConfigPathNotFound
        } catch let error as DecodingError {
            throw Error.initializationFailed(underlyingError: String(describing: error))
        } catch {
            throw Error.initializationFailed(underlyingError: error.localizedDescription)
        }
    }
}
