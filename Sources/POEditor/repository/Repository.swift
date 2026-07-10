//
//  Created by Nicolas Bush on 19/02/2023.
//

import Foundation

protocol Repository: Sendable {
    func getLanguages() async throws -> [Language]
    func getTranslationFileURL(language: String, type: ExportProjectType) async throws -> URL
    func getTerms(language: String) async throws -> [Term]
}
