//
//  Created by Nicolas Bush on 19/02/2023.
//

import Foundation

enum POEditorService: Service {
    case getLanguages(configuration: POEditorConfiguration)
    case getTerms(configuration: POEditorConfiguration, language: String)
    case export(configuration: POEditorConfiguration, language: String, type: ExportProjectType)

    var method: HTTPMethod {
        switch self {
            case .getLanguages:
                .post
            case .export:
                .post
            case .getTerms:
                .post
        }
    }

    var path: String {
        switch self {
            case let .getLanguages(configuration):
                "\(configuration.apiPath)/languages/list"
            case let .export(configuration, _, _):
                "\(configuration.apiPath)/projects/export"
            case let .getTerms(configuration, _):
                "\(configuration.apiPath)/terms/list"
        }
    }

    var body: ServiceBody? {
        switch self {
            case let .getLanguages(configuration):
                .formData(
                    values: [
                        URLQueryItem(name: "api_token", value: configuration.apiToken),
                        URLQueryItem(name: "id", value: configuration.projectId),
                    ]
                )
            case let .export(configuration, language, type):
                .formData(
                    values: [
                        URLQueryItem(name: "api_token", value: configuration.apiToken),
                        URLQueryItem(name: "id", value: configuration.projectId),
                        URLQueryItem(name: "language", value: language),
                        URLQueryItem(name: "type", value: type.rawValue),
                    ]
                )
            case let .getTerms(configuration, language):
                .formData(
                    values: [
                        URLQueryItem(name: "api_token", value: configuration.apiToken),
                        URLQueryItem(name: "id", value: configuration.projectId),
                        URLQueryItem(name: "language", value: language),
                    ]
                )
        }
    }

    var queryParameters: QueryParameters? {
        nil
    }
}
