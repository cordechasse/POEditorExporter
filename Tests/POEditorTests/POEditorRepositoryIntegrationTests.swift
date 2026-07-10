@testable import POEditor
import Foundation
import Testing

@Suite("POEditorRepository integration")
struct POEditorRepositoryIntegrationTests {
    private let configuration = POEditorConfiguration(
        apiPath: "https://api.poeditor.com/v2",
        apiToken: "token-123",
        projectId: "42"
    )

    @Test("getLanguages decodes the response payload")
    func getLanguagesDecodesResponse() async throws {
        let payload = Data(#"""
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
        let handler = POEditorRepository(configuration: configuration)

        let languages = try await API.$transport.withValue({ _ in (payload, 200) }) {
            try await handler.getLanguages()
        }

        #expect(languages.map(\.code) == ["fr", "en"])
    }

    @Test("getTranslationFileURL decodes the export url")
    func getTranslationFileURLDecodesResponse() async throws {
        let payload = Data(#"""
        {
          "response": { "status": "success", "code": "200", "message": "OK" },
          "result": { "url": "https://api.poeditor.com/v2/download/fr.strings" }
        }
        """#.utf8)
        let handler = POEditorRepository(configuration: configuration)

        let url = try await API.$transport.withValue({ _ in (payload, 200) }) {
            try await handler.getTranslationFileURL(language: "fr", type: .appleStrings)
        }

        #expect(url.absoluteString == "https://api.poeditor.com/v2/download/fr.strings")
    }

    @Test("propagates APIError.serverError on 5xx responses")
    func serverErrorIsPropagated() async {
        let handler = POEditorRepository(configuration: configuration)

        await #expect(throws: APIError.self) {
            try await API.$transport.withValue({ _ in (Data(), 500) }) {
                _ = try await handler.getLanguages()
            }
        }
    }

    @Test("transport receives the request built by POEditorService")
    func transportReceivesExpectedRequest() async throws {
        let payload = Data(#"""
        {
          "response": { "status": "success", "code": "200", "message": "OK" },
          "result": { "languages": [] }
        }
        """#.utf8)
        let recorder = RequestRecorder()
        let handler = POEditorRepository(configuration: configuration)

        _ = try await API.$transport.withValue({ request in
            await recorder.record(request)
            return (payload, 200)
        }) {
            try await handler.getLanguages()
        }

        let recorded = try #require(await recorder.requests.first)
        #expect(recorded.url?.absoluteString == "https://api.poeditor.com/v2/languages/list")
        #expect(recorded.httpMethod == "POST")
    }
}

private actor RequestRecorder {
    private(set) var requests: [URLRequest] = []

    func record(_ request: URLRequest) {
        requests.append(request)
    }
}
