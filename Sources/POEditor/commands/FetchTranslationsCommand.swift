//
//  Created by Nicolas Bush on 19/02/2023.
//

import ArgumentParser
import Foundation
import Progress

public struct FetchTranslationsCommand: AsyncParsableCommand {
    @Option(help: "POEditor read token")
    var token: String

    @Option(help: "POEditor project id")
    var project_id: String

    @Option(help: "Output directory path")
    var output: String

    @Option(help: "API path")
    var apiPath: String = "https://api.poeditor.com/v2"

    /// Configuration for ParsableCommand
    public static let configuration = CommandConfiguration(
        commandName: "export",
        abstract: "Export translations tool",
        version: poeditorVersion
    )

    public init() {}

    public func run() async throws {
        print("🚀 Starting generating POEditor translations files")
        print("> token=\(token)")
        print("> project_id=\(project_id)")
        print("> output=\(output)")

        let outputUrl = URL(fileURLWithPath: output, isDirectory: true)

        let poEditorConfiguration = POEditorConfiguration(apiPath: apiPath, apiToken: token, projectId: project_id)
        let repository = POEditorRepository(configuration: poEditorConfiguration)

        // Get the languages list
        let languages = try await repository.getLanguages()

        // Create a progressBar
        var progressBar = ProgressBar(count: languages.count)

        // Create the target directories
        try languages.forEach {
            let targetDirectory = $0.getTargetDirectory(from: outputUrl)
            try FileManager.default.createDirectory(at: targetDirectory, withIntermediateDirectories: true, attributes: nil)
        }

        // Storage for failures
        let failureStore = FailureStore()

        // Loop async on all languages: fetch terms + write .strings files
        await withTaskGroup(of: Void.self) { group in
            for language in languages {
                _ = group.addTaskUnlessCancelled {
                    do {
                        let terms = try await repository.getTerms(language: language.code)

                        let generator = StringsFileGenerator()

                        // Localizable.strings avec métadonnées (tags, @deprecated, Fuzzy)
                        let translationFileUrl = language.getTargetTranslationFile(from: outputUrl)
                        let localizableContent = generator.renderLocalizable(terms)
                        try localizableContent.write(to: translationFileUrl, atomically: true, encoding: .utf8)

                        // InfoPlist.strings : format minimal, filtre sur NS/CF
                        let infoPlistTerms = terms.filter {
                            $0.term.hasPrefix("NS") || $0.term.hasPrefix("CF")
                        }
                        if !infoPlistTerms.isEmpty {
                            let targetDirectory = language.getTargetDirectory(from: outputUrl)
                            let infoPlistFile = targetDirectory.appendingPathComponent("InfoPlist.strings")
                            let infoPlistContent = generator.renderInfoPlist(infoPlistTerms)
                            try infoPlistContent.write(to: infoPlistFile, atomically: true, encoding: .utf8)
                        }
                    }
                    catch {
                        await failureStore.append(language)
                    }
                }

                // Update progressBar
                for await _ in group {
                    progressBar.next()
                }
            }

            progressBar.next()

            // Display final result
            let failedItems = await failureStore.items

            if !failedItems.isEmpty {
                print("☠️ Download(s) failed on \(failedItems.map { $0.code })")
            }
            else {
                let report = Report()
                try? report.writeReport(toDirectory: outputUrl,
                                        cliVersion: FetchTranslationsCommand.configuration.version,
                                        config: poEditorConfiguration, languages: languages)
                print("🏁 Export successfull")
            }
        }
    }
}

/// On créé un FailureStore actor afin qu'on puisse stocker les recording qui ont échoués
private actor FailureStore {
    var items = [Language]()

    func append(_ language: Language) {
        items.append(language)
    }
}
