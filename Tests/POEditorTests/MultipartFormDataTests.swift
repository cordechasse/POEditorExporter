@testable import POEditor
import Foundation
import Testing

@Suite("Multipart form data")
struct MultipartFormDataTests {
    @Test("text field encodes name, headers and value")
    func textField() throws {
        let field = MultipartFormDataText(name: "field", value: "hello")

        let data = field.getField(boundary: "BOUND")

        let string = try #require(String(data: data, encoding: .utf8))
        #expect(string.hasPrefix("--BOUND\r\n"))
        #expect(string.contains(#"Content-Disposition: form-data; name="field""#))
        #expect(string.contains("Content-Transfer-Encoding: 8bit"))
        #expect(string.hasSuffix("\r\n\r\nhello\r\n"))
    }

    @Test("file field encodes filename, mime type and payload")
    func fileField() throws {
        let payload = Data("payload".utf8)
        let field = MultipartFormDataFile(name: "upload", filename: "a.txt", mimeType: "text/plain", data: payload)

        let data = field.getField(boundary: "BOUND")

        let string = try #require(String(data: data, encoding: .utf8))
        #expect(string.contains(#"name="upload""#))
        #expect(string.contains(#"filename="a.txt""#))
        #expect(string.contains("Content-Type: text/plain\r\n"))
        #expect(string.hasSuffix("\r\n\r\npayload\r\n"))
    }
}
