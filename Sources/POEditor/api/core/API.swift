//
// Created by Nicolas Bush on 17/06/2022.
//

import Foundation

public enum API {
    /// HTTP transport signature — takes a request, returns the raw payload and status code.
    public typealias HTTPTransport = @Sendable (URLRequest) async throws -> (Data, Int)

    /// Injectable transport. Override in tests via `API.$transport.withValue(stub) { … }`.
    @TaskLocal public static var transport: HTTPTransport = { request in
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let statusCode = (response as? HTTPURLResponse)?.statusCode else {
            throw APIError.expectationFailed(description: "no StatusCode")
        }
        return (data, statusCode)
    }

    /// Décodeur des données JSON
    public static let jsonDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()

    /// Encodeur des données JSON
    public static let jsonEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
    }()

    /// Fetch les données JSON sur le serveur en asynchrone
    /// - Parameter urlRequest : La requete
    /// - Returns : l'objet T
    static func fetch<T: Decodable>(urlRequest: URLRequest) async throws -> T {
        let rawData = try await fetchRawData(urlRequest: urlRequest)
        return try rawData.decoded(decoder: jsonDecoder)
    }

    /// Fetch les données brutes sur le serveur en asynchrone
    /// - Parameter urlRequest : la requete
    /// - Returns : des Data
    static func fetchRawData(urlRequest: URLRequest) async throws -> Data {
        let (data, rawStatusCode) = try await transport(urlRequest)
        try validate(rawStatusCode: rawStatusCode, urlRequest: urlRequest, data: data)
        return data
    }

    /// Download des datas depuis le serveur en asynchrone
    /// - Parameter urlRequest : la requete
    /// - Returns : l'URL ou est stocké le fichier temporaire
    static func download(urlRequest: URLRequest) async throws -> URL {
        let (data, rawStatusCode) = try await transport(urlRequest)
        try validate(rawStatusCode: rawStatusCode, urlRequest: urlRequest, data: data)

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try data.write(to: tempURL, options: .atomic)
        return tempURL
    }

    /// Envoi les données sur le serveur sans lire le resultat retourné
    static func send(urlRequest: URLRequest) async throws {
        _ = try await fetchRawData(urlRequest: urlRequest)
    }

    private static func validate(rawStatusCode: Int, urlRequest: URLRequest, data: Data?) throws {
        guard (200 ..< 300).contains(rawStatusCode) else {
            let statusCode = HTTPStatusCode(rawValue: rawStatusCode) ?? .custom(code: rawStatusCode)
            throw APIError.serverError(urlRequest: urlRequest, statusCode: statusCode, rawResponse: data)
        }
    }
}
