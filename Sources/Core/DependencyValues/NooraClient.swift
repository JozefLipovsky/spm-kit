//
//  NooraClient.swift
//  SPMKit
//
//  Created by Jozef Lipovsky on 2025-12-06.
//

import Dependencies
import DependenciesMacros
import Noora

/// A client for interacting with `Noora` library components.
@DependencyClient
package struct NooraClient: Sendable {
    /// Prompts the user for text input.
    /// If a value is provided for the `argument` parameter, it is returned immediately without prompting the user.
    /// - Parameters:
    ///   - configuration: The configuration for the prompt.
    ///   - argument: An optional pre-provided argument value.
    /// - Returns: The user's input or the pre-provided argument.
    package var textInput:
        @Sendable (
            _ configuration: NooraPromptConfiguration,
            _ argument: String?
        ) async -> String = { _, _ in "" }

    /// Prompts the user to select a testing library.
    /// If a value is provided for the `argument` parameter, it is returned immediately without prompting the user.
    /// - Parameters:
    ///   - configuration: The configuration for the prompt.
    ///   - argument: An optional pre-provided testing library.
    /// - Returns: The selected testing library or the pre-provided argument.
    package var testingLibrarySelection:
        @Sendable (
            _ configuration: NooraPromptConfiguration,
            _ argument: TestingLibrary?
        ) async -> TestingLibrary = { _, _ in .swiftTesting }

    /// Prompts the user to select platform(s) and their versions.
    /// If a value is provided for the `argument` parameter, it is returned immediately without prompting the user.
    /// - Parameters:
    ///   - configuration: The configuration for the prompt.
    ///   - argument: An optional array of pre-provided platform versions.
    /// - Returns: The selected platform versions or the pre-provided argument.
    package var platformsSelection:
        @Sendable (
            _ configuration: NooraPromptConfiguration,
            _ argument: [any PlatformVersion]?
        ) async -> [any PlatformVersion] = { _, _ in [] }

    /// Prompts the user to select a product type.
    /// If a value is provided for the `argument` parameter, it is returned immediately without prompting the user.
    /// - Parameters:
    ///   - configuration: The configuration for the prompt.
    ///   - argument: An optional pre-provided product type.
    /// - Returns: The selected product type or the pre-provided argument.
    package var productTypeSelection:
        @Sendable (
            _ configuration: NooraPromptConfiguration,
            _ argument: ProductType?
        ) async -> ProductType = { _, _ in .library }

    /// A closure type representing an asynchronous operation that can report progress updates.
    /// - Parameter task: A closure that accepts a progress message string and can throw errors.
    package typealias Operation = @Sendable (_ task: @escaping @Sendable (String) -> Void) async throws -> any Sendable

    /// Executes an operation while presenting a progress spinner.
    /// - Parameters:
    ///   - message: The initial message to display with the spinner.
    ///   - successMessage: The message to display when the operation completes successfully.
    ///   - errorMessage: The message to display when the operation fails.
    ///   - operation: The asynchronous operation to execute, which can update the progress message.
    /// - Returns: The result of the operation.
    /// - Throws: An error if the operation fails.
    package var progress:
        @Sendable (
            _ message: String,
            _ successMessage: String,
            _ errorMessage: String,
            _ operation: @escaping Operation
        ) async throws -> any Sendable = { _, _, _, _ in () }

    /// Prompts the user with a yes/no choice.
    /// If `shouldSkip` is `true`, it returns `false` immediately without prompting the user.
    /// - Parameters:
    ///   - configuration: The configuration for the prompt.
    ///   - shouldSkip: A boolean indicating whether the prompt should be skipped.
    /// - Returns: The user's choice or `false` if skipped.
    package var yesOrNoConfirmation:
        @Sendable (
            _ configuration: NooraPromptConfiguration,
            _ shouldSkip: Bool
        ) async -> Bool = { _, _ in false }

    /// Prompts the user to select dependencies from a list of options.
    /// - Parameters:
    ///   - configuration: The configuration for the prompt.
    ///   - options: The list of available dependencies.
    /// - Returns: The selected dependencies.
    package var dependenciesSelection:
        @Sendable (
            _ configuration: NooraPromptConfiguration,
            _ options: [PackageDependency]
        ) async -> [PackageDependency] = { _, _ in [] }

    /// Prompts the user to select a target from a list of options.
    /// - Parameters:
    ///   - configuration: The configuration for the prompt.
    ///   - options: The list of available targets.
    /// - Returns: The selected target.
    package var targetSelection:
        @Sendable (
            _ configuration: NooraPromptConfiguration,
            _ options: [PackageDependency]
        ) async -> PackageDependency = { _, _ in .target(.init(name: "Mock", type: .other)) }

    /// Prompts the user to select a layer package directory.
    /// - Parameters:
    ///   - configuration: The configuration for the prompt.
    ///   - options: The available layer package directories.
    /// - Returns: The selected layer package.
    package var layerSelection:
        @Sendable (
            _ configuration: NooraPromptConfiguration,
            _ options: [LayerPackage]
        ) async -> LayerPackage = { _, _ in .init(path: "/Mock") }

    /// Posts an info message to inform the user about an issue.
    /// - Parameters:
    ///   - message: The message to display.
    package var info: @Sendable (_ message: String) async -> Void = { _ in }
}

extension NooraClient: DependencyKey {
    /// The live implementation of `NooraClient`.
    package static var liveValue: Self {
        Self(
            textInput: { configuration, argument in
                guard let argument, !argument.isEmpty else {
                    return textInputPrompt(configuration)
                }

                return argument
            },
            testingLibrarySelection: { configuration, argument in
                guard let argument else {
                    return testingLibraryPrompt(configuration)
                }

                return argument
            },
            platformsSelection: { configuration, argument in
                guard let argument, !argument.isEmpty else {
                    return selectedPlatformVersionsPrompt(configuration)
                }

                return argument
            },
            productTypeSelection: { configuration, argument in
                guard let argument else {
                    return productTypePrompt(configuration)
                }

                return argument
            },
            progress: { message, successMessage, errorMessage, operation in
                try await Noora().progressStep(
                    message: message,
                    successMessage: successMessage,
                    errorMessage: errorMessage,
                    showSpinner: true
                ) { messageUpdate in
                    try await operation(messageUpdate)
                }
            },
            yesOrNoConfirmation: { configuration, shouldSkip in
                guard shouldSkip else {
                    return yesOrNoChoicePrompt(configuration)
                }

                return false
            },
            dependenciesSelection: { configuration, options in
                dependenciesPrompt(configuration, options: options)
            },
            targetSelection: { configuration, options in
                targetPrompt(configuration, options: options)
            },
            layerSelection: { configuration, options in
                Noora().singleChoicePrompt(
                    title: configuration.title,
                    question: configuration.question,
                    options: options,
                    description: configuration.description
                )
            },
            info: { message in
                Noora().info(InfoAlert(stringLiteral: message))
            }
        )
    }
}

package extension DependencyValues {
    /// A client for interacting with `Noora` library components.
    var nooraClient: NooraClient {
        get { self[NooraClient.self] }
        set { self[NooraClient.self] = newValue }
    }
}

private extension NooraClient {
    static func textInputPrompt(_ configuration: NooraPromptConfiguration) -> String {
        Noora().textPrompt(
            title: configuration.title,
            prompt: configuration.question,
            description: configuration.description,
            validationRules: configuration.validationRules
        )
    }

    static func testingLibraryPrompt(_ configuration: NooraPromptConfiguration) -> TestingLibrary {
        let testingLibrary: TestingLibrary = Noora().singleChoicePrompt(
            title: configuration.title,
            question: configuration.question,
            description: configuration.description,
        )

        return testingLibrary
    }

    static func selectedPlatformVersionsPrompt(_ configuration: NooraPromptConfiguration) -> [any PlatformVersion] {
        let selectedPlaforms: [SupportedPlatform] = Noora().multipleChoicePrompt(
            title: configuration.title,
            question: configuration.question,
            description: configuration.description,
            minLimit: .limited(count: 1, errorMessage: configuration.minLimitError)
        )

        var selectedPlatformVersions: [any PlatformVersion] = []
        selectedPlaforms.forEach { platform in
            switch platform {
                case .iOS:
                    let iOSVersion: IOSVersion = Noora().singleChoicePrompt(
                        title: platform.versionSelectionPromptTitle,
                        question: platform.versionSelectionPromptQuestion
                    )

                    selectedPlatformVersions.append(iOSVersion)
                case .macOS:
                    let macOSVersion: MacOSVersion = Noora().singleChoicePrompt(
                        title: platform.versionSelectionPromptTitle,
                        question: platform.versionSelectionPromptQuestion
                    )

                    selectedPlatformVersions.append(macOSVersion)
                case .tvOS:
                    let tvOSVersion: TVOSVersion = Noora().singleChoicePrompt(
                        title: platform.versionSelectionPromptTitle,
                        question: platform.versionSelectionPromptQuestion
                    )

                    selectedPlatformVersions.append(tvOSVersion)
                case .visionOS:
                    let visionOSVersion: VisionOSVersion = Noora().singleChoicePrompt(
                        title: platform.versionSelectionPromptTitle,
                        question: platform.versionSelectionPromptQuestion
                    )

                    selectedPlatformVersions.append(visionOSVersion)
                case .watchOS:
                    let watchOSVersion: WatchOSVersion = Noora().singleChoicePrompt(
                        title: platform.versionSelectionPromptTitle,
                        question: platform.versionSelectionPromptQuestion
                    )

                    selectedPlatformVersions.append(watchOSVersion)
            }
        }

        return selectedPlatformVersions
    }

    static func productTypePrompt(_ configuration: NooraPromptConfiguration) -> ProductType {
        let productType: ProductType = Noora().singleChoicePrompt(
            title: configuration.title,
            question: configuration.question,
            description: configuration.description
        )

        return productType
    }

    static func yesOrNoChoicePrompt(_ configuration: NooraPromptConfiguration) -> Bool {
        Noora().yesOrNoChoicePrompt(
            title: configuration.title,
            question: configuration.question,
            defaultAnswer: true,
            description: configuration.description
        )
    }

    static func dependenciesPrompt(
        _ configuration: NooraPromptConfiguration,
        options: [PackageDependency]
    ) -> [PackageDependency] {
        Noora().multipleChoicePrompt(
            title: configuration.title,
            question: configuration.question,
            options: options,
            description: configuration.description
        )
    }

    static func targetPrompt(
        _ configuration: NooraPromptConfiguration,
        options: [PackageDependency]
    ) -> PackageDependency {
        Noora().singleChoicePrompt(
            title: configuration.title,
            question: configuration.question,
            options: options,
            description: configuration.description
        )
    }
}
