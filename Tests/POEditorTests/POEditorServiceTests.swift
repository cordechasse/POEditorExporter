@testable import POEditor
import Foundation
import Testing

@Suite("POEditor service requests")
struct POEditorServiceTests {
    private let configuration = POEditorConfiguration(
        apiPath: "https://api.poeditor.com/v2",
        apiToken: "token-123",
        projectId: "42"
    )

    @Test("getLanguages builds a POST request to /languages/list")
    func getLanguagesRequest() throws {
        let request = try POEditorService.getLanguages(configuration: configuration).asURLRequest()

        #expect(request.httpMethod == "POST")
        #expect(request.url?.absoluteString == "https://api.poeditor.com/v2/languages/list")
        #expect(request.value(forHTTPHeaderField: "Accept") == "application/json")

        let body = try #require(request.httpBody.flatMap { String(data: $0, encoding: .utf8) })
        #expect(body.contains("api_token=token-123"))
        #expect(body.contains("id=42"))
    }

    @Test("export includes language and export type")
    func exportRequest() throws {
        let service = POEditorService.export(configuration: configuration, language: "fr", type: .appleStrings)

        let request = try service.asURLRequest()

        #expect(request.httpMethod == "POST")
        #expect(request.url?.absoluteString == "https://api.poeditor.com/v2/projects/export")

        let body = try #require(request.httpBody.flatMap { String(data: $0, encoding: .utf8) })
        #expect(body.contains("api_token=token-123"))
        #expect(body.contains("id=42"))
        #expect(body.contains("language=fr"))
        #expect(body.contains("type=apple_strings"))
    }

    @Test("getTerms includes language")
    func getTermsRequest() throws {
        let service = POEditorService.getTerms(configuration: configuration, language: "en")

        let request = try service.asURLRequest()

        #expect(request.httpMethod == "POST")
        #expect(request.url?.absoluteString == "https://api.poeditor.com/v2/terms/list")

        let body = try #require(request.httpBody.flatMap { String(data: $0, encoding: .utf8) })
        #expect(body.contains("api_token=token-123"))
        #expect(body.contains("id=42"))
        #expect(body.contains("language=en"))
    }

    @Test(
        "export type raw values match POEditor API contract",
        arguments: zip(
            [ExportProjectType.appleStrings, .androidStrings, .keyValueJson, .rise360Xliff, .json],
            ["apple_strings", "android_strings", "key_value_json", "rise_360_xliff", "json"]
        )
    )
    func exportTypeRawValues(type: ExportProjectType, expected: String) {
        #expect(type.rawValue == expected)
    }
}
