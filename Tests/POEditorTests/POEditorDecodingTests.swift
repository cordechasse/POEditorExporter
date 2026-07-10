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

    @Test("decodes a term")
    func decodesTerm() throws {
        let json = Data(#"""
        { "term": "welcome_title", "tags": ["ui", "onboarding"] }
        """#.utf8)

        let term = try API.jsonDecoder.decode(Term.self, from: json)

        #expect(term.term == "welcome_title")
        #expect(term.tags == ["ui", "onboarding"])
    }
}
