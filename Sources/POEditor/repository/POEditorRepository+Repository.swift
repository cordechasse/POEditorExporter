//
//  Created by Nicolas Bush on 19/02/2023.
//

import Foundation

extension POEditorRepository: Repository {
    /// Fetch the available languages asynchronisly
    /// - Returns: List of available languages
    func getLanguages() async throws -> [Language] {
        let request = POEditorService.getLanguages(configuration: configuration)
        let response: POEditorResponse<Languages> = try await request.fetch()
        return response.result.languages
    }

    /// Fetch the translation file URL
    /// - Parameters:
    ///   - language: the language
    ///   - type: the type of export
    /// - Returns: the file URL (available 10 min)
    func getTranslationFileURL(language: String, type: ExportProjectType) async throws -> URL {
        let request = POEditorService.export(configuration: configuration,
                                             language: language,
                                             type: type)
        let response: POEditorResponse<ExportProjectResult> = try await request.fetch()
        return response.result.url
    }

    /// Fetch the terms with their translation, tags, comment for a given language.
    /// - Parameter language: the language code
    /// - Returns: the terms
    func getTerms(language: String) async throws -> [Term] {
        let request = POEditorService.getTerms(configuration: configuration, language: language)
        let response: POEditorResponse<Terms> = try await request.fetch()
        return response.result.terms
    }
}
