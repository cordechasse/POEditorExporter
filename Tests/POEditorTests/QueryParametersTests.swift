@testable import POEditor
import Foundation
import Testing

@Suite("Query parameters")
struct QueryParametersTests {
    @Test("adds a scalar value as a URLQueryItem")
    func addsScalar() {
        var params = QueryParameters()

        params.add(name: "page", value: 3)

        #expect(params.queryItems == [URLQueryItem(name: "page", value: "3")])
    }

    @Test("expands an array into repeated [] items")
    func addsArray() {
        var params = QueryParameters()

        params.add(name: "tags", value: ["ui", "onboarding"])

        #expect(params.queryItems == [
            URLQueryItem(name: "tags[]", value: "ui"),
            URLQueryItem(name: "tags[]", value: "onboarding"),
        ])
    }

    @Test("merge appends the other collection")
    func mergeAppends() {
        var a = QueryParameters()
        a.add(name: "one", value: 1)
        var b = QueryParameters()
        b.add(name: "two", value: 2)

        a.merge(with: b)

        #expect(a.queryItems.map(\.name) == ["one", "two"])
        #expect(a.queryItems.map(\.value) == ["1", "2"])
    }
}
