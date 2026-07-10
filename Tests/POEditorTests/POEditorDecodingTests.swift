@testable import POEditor
import Foundation
import Testing

@Suite("POEditor JSON decoding")
struct POEditorDecodingTests {
    @Test("decodes a languages response")
    func decodesLanguagesResponse() throws {
        let json = Data(#"""
        {
          "response": { "status": "success", "code": "200", "message": "OK" },
          "result": {
            "languages": [
              { "name": "French", "code": "fr" },
              { "name": "English", "code": "en" }
            ]
          }
        }
        """#.utf8)

        let response = try API.jsonDecoder.decode(POEditorResponse<Languages>.self, from: json)

        #expect(response.response.status == "success")
        #expect(response.response.code == "200")
        #expect(response.result.languages.count == 2)
        #expect(response.result.languages.first?.code == "fr")
        #expect(response.result.languages.last?.name == "English")
    }

    @Test("decodes an export project result")
    func decodesExportProjectResult() throws {
        let json = Data(#"""
        {
          "response": { "status": "success", "code": "200", "message": "OK" },
          "result": { "url": "https://api.poeditor.com/v2/download/xyz.strings" }
        }
        """#.utf8)

        let response = try API.jsonDecoder.decode(POEditorResponse<ExportProjectResult>.self, from: json)

        #expect(response.result.url.absoluteString == "https://api.poeditor.com/v2/download/xyz.strings")
    }

    @Test("decodes a term without translation")
    func decodesTerm() throws {
        let json = Data(#"""
        { "term": "welcome_title", "tags": ["ui", "onboarding"] }
        """#.utf8)

        let term = try API.jsonDecoder.decode(Term.self, from: json)

        #expect(term.term == "welcome_title")
        #expect(term.tags == ["ui", "onboarding"])
        #expect(term.translation == nil)
    }

    @Test("decodes a term with translation, comment, fuzzy")
    func decodesTermWithTranslation() throws {
        let json = Data(#"""
        {
          "term": "welcome_title",
          "tags": ["ui", "deprecated_3.2"],
          "comment": "Shown on first launch",
          "translation": {
            "content": "Bienvenue",
            "fuzzy": 1,
            "proofread": 0
          }
        }
        """#.utf8)

        let term = try API.jsonDecoder.decode(Term.self, from: json)

        #expect(term.term == "welcome_title")
        #expect(term.tags == ["ui", "deprecated_3.2"])
        #expect(term.comment == "Shown on first launch")
        #expect(term.translation?.content == "Bienvenue")
        #expect(term.translation?.fuzzy == true)
    }

    @Test("decodes a plural term without failing (content is nil)")
    func decodesPluralTermGracefully() throws {
        let json = Data(#"""
        {
          "term": "items",
          "tags": [],
          "translation": {
            "content": { "one": "1 item", "other": "%d items" },
            "fuzzy": 0
          }
        }
        """#.utf8)

        let term = try API.jsonDecoder.decode(Term.self, from: json)

        #expect(term.term == "items")
        #expect(term.translation?.content == nil)
    }

    @Test("decodes a terms list response")
    func decodesTermsResponse() throws {
        let json = Data(#"""
        {
          "response": { "status": "success", "code": "200", "message": "OK" },
          "result": {
            "terms": [
              { "term": "a", "tags": [], "translation": { "content": "A", "fuzzy": 0 } },
              { "term": "b", "tags": ["deprecated_1.0"], "translation": { "content": "B", "fuzzy": 0 } }
            ]
          }
        }
        """#.utf8)

        let response = try API.jsonDecoder.decode(POEditorResponse<Terms>.self, from: json)

        #expect(response.result.terms.count == 2)
        #expect(response.result.terms.first?.translation?.content == "A")
        #expect(response.result.terms.last?.tags == ["deprecated_1.0"])
    }
}
